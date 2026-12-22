import type { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import type { Client } from 'pg';
import request from 'supertest';
import { AppModule } from '../../src/app.module';
import { bearer, cleanupUsers, openOwnerClient, signup, uniqueEmail } from '../helpers/cp1';

describe('therapist role signup and code connection (integration)', () => {
  let app: INestApplication;
  let owner: Client;
  const emails: string[] = [];

  beforeAll(async () => {
    owner = await openOwnerClient();
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication({ logger: false });
    await app.init();
  });

  afterAll(async () => {
    await app.close();
    await cleanupUsers(owner, emails);
    await owner.end();
  });

  it('connects a patient to a therapist by code and gates data until verified', async () => {
    const therapistEmail = uniqueEmail('therapist');
    const patientEmail = uniqueEmail('patient');
    emails.push(therapistEmail, patientEmail);

    const therapist = (await signup(app, therapistEmail, 'therapist')).auth;
    const patient = (await signup(app, patientEmail)).auth;
    expect(therapist.user.role).toBe('therapist');
    expect(patient.user.role).toBe('patient');

    const onboarding = await request(app.getHttpServer())
      .post('/v1/therapist/onboarding')
      .set('Authorization', bearer(therapist.accessToken))
      .send({
        licenceNumber: 'SYNTH-1234',
        professionalBody: 'Synthetic Body',
        countryOfPractice: 'XX',
      })
      .expect(201);
    const code = onboarding.body.data.connectionCode as string;
    expect(code).toMatch(/^[0-9A-F]{4}(-[0-9A-F]{4}){3}$/);

    const connected = await request(app.getHttpServer())
      .post('/v1/patient/connections/by-code')
      .set('Authorization', bearer(patient.accessToken))
      .send({ code: code.toLowerCase().replace(/-/g, '') })
      .expect(200);
    expect(connected.body.data.state).toBe('awaiting_patient_confirmation');
    const connectionId = connected.body.data.id as string;

    const pending = await request(app.getHttpServer())
      .get('/v1/patient/connections/pending')
      .set('Authorization', bearer(patient.accessToken))
      .expect(200);
    expect(pending.body.data).toHaveLength(1);

    await request(app.getHttpServer())
      .post(`/v1/patient/connections/${connectionId}/confirm`)
      .set('Authorization', bearer(patient.accessToken))
      .expect(200);

    const active = await request(app.getHttpServer())
      .get('/v1/patient/connections')
      .set('Authorization', bearer(patient.accessToken))
      .expect(200);
    expect(active.body.data).toHaveLength(1);

    // Acknowledgements alone are not enough: unverified therapists see no patients.
    await request(app.getHttpServer())
      .post('/v1/therapist/acknowledgements')
      .set('Authorization', bearer(therapist.accessToken))
      .send({ dsa: true, crisisResponsibilities: true, emergencyStatement: true })
      .expect(200);
    await request(app.getHttpServer())
      .get('/v1/therapist/patients')
      .set('Authorization', bearer(therapist.accessToken))
      .expect(403);

    await owner.query(
      `UPDATE therapist_profiles SET verification_status = 'verified', verified_at = now()
        WHERE user_id = $1`,
      [therapist.user.id],
    );
    const list = await request(app.getHttpServer())
      .get('/v1/therapist/patients')
      .set('Authorization', bearer(therapist.accessToken))
      .expect(200);
    const groups = list.body.data as Record<string, unknown[]>;
    const all = Object.values(groups).flat();
    expect(all).toHaveLength(1);
    expect((all[0] as { patientId: string }).patientId).toBe(patient.user.id);
  });

  it('rejects unknown connection codes', async () => {
    const patientEmail = uniqueEmail('patient');
    emails.push(patientEmail);
    const patient = (await signup(app, patientEmail)).auth;
    await request(app.getHttpServer())
      .post('/v1/patient/connections/by-code')
      .set('Authorization', bearer(patient.accessToken))
      .send({ code: 'AAAA-BBBB-CCCC-DDDD' })
      .expect(404);
  });
});
