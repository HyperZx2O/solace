import { randomBytes } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { FieldEncryptionService, aadFor } from '../../common/crypto/field-encryption.service';
import { KEY_PROVIDER, type KeyProvider } from '../../common/crypto/key-provider';
import { PrismaService } from '../../common/prisma.service';
import { ApiError } from '../../common/errors';
import type { AuthenticatedUser } from '../auth/auth.types';

@Injectable()
export class TherapistService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly fieldEncryption: FieldEncryptionService,
    @Inject(KEY_PROVIDER) private readonly keyProvider: KeyProvider,
  ) {}

  private view(profile: {
    id: string;
    userId: string;
    verificationStatus: string;
    professionalBody: string;
    countryOfPractice: string;
    verifiedAt: Date | null;
    expiresAt: Date | null;
    mfaEnabled: boolean;
    connectionCode: string;
    dsaAcceptedAt: Date | null;
    crisisResponsibilitiesAcceptedAt: Date | null;
    emergencyStatementAcceptedAt: Date | null;
  }) {
    return {
      id: profile.id,
      userId: profile.userId,
      verificationStatus: profile.verificationStatus,
      professionalBody: profile.professionalBody,
      countryOfPractice: profile.countryOfPractice,
      verifiedAt: profile.verifiedAt,
      expiresAt: profile.expiresAt,
      mfaEnabled: profile.mfaEnabled,
      connectionCode: profile.connectionCode,
      acknowledgements: {
        dsa: profile.dsaAcceptedAt !== null,
        crisisResponsibilities: profile.crisisResponsibilitiesAcceptedAt !== null,
        emergencyStatement: profile.emergencyStatementAcceptedAt !== null,
      },
    };
  }

  async onboarding(
    user: AuthenticatedUser,
    input: { licenceNumber: string; professionalBody: string; countryOfPractice: string },
  ): Promise<ReturnType<TherapistService['view']>> {
    if (user.role !== 'therapist') {
      throw new ApiError('FORBIDDEN', 'Therapist role required');
    }
    const key = this.keyProvider.current();
    const ciphertext = this.fieldEncryption.encrypt(
      input.licenceNumber,
      aadFor('therapist_profiles', 'licence_ciphertext', user.id),
    );
    const connectionCode = randomBytes(10)
      .toString('hex')
      .toUpperCase()
      .match(/.{4}/g)!
      .join('-');
    const profile = await this.prisma.therapistProfile.upsert({
      where: { userId: user.id },
      create: {
        userId: user.id,
        licenceCiphertext: ciphertext,
        keyId: key.keyId,
        connectionCode,
        professionalBody: input.professionalBody,
        countryOfPractice: input.countryOfPractice,
      },
      update: {
        licenceCiphertext: ciphertext,
        keyId: key.keyId,
        professionalBody: input.professionalBody,
        countryOfPractice: input.countryOfPractice,
      },
    });
    return this.view(profile);
  }

  async acknowledge(
    user: AuthenticatedUser,
    input: { dsa: boolean; crisisResponsibilities: boolean; emergencyStatement: boolean },
  ): Promise<null> {
    if (!input.dsa || !input.crisisResponsibilities || !input.emergencyStatement) {
      throw new ApiError('VALIDATION_FAILED', 'All therapist acknowledgements are required');
    }
    const profile = await this.prisma.therapistProfile.findUnique({ where: { userId: user.id } });
    if (!profile) {
      throw new ApiError('NOT_FOUND', 'Therapist profile not found');
    }
    await this.prisma.therapistProfile.update({
      where: { userId: user.id },
      data: {
        dsaAcceptedAt: profile.dsaAcceptedAt ?? new Date(),
        crisisResponsibilitiesAcceptedAt: profile.crisisResponsibilitiesAcceptedAt ?? new Date(),
        emergencyStatementAcceptedAt: profile.emergencyStatementAcceptedAt ?? new Date(),
      },
    });
    return null;
  }

  async profile(user: AuthenticatedUser) {
    const profile = await this.prisma.therapistProfile.findUnique({ where: { userId: user.id } });
    if (!profile) throw new ApiError('NOT_FOUND', 'Therapist profile not found');
    return this.view(profile);
  }

  /**
   * Safety gate: no patient data is visible until onboarding, all three
   * acknowledgements and licence verification have passed. Active connection
   * confirmation is enforced separately by each patient query.
   */
  async requirePatientAccess(therapistId: string): Promise<void> {
    const profile = await this.prisma.therapistProfile.findUnique({
      where: { userId: therapistId },
    });
    if (!profile) {
      throw new ApiError('FORBIDDEN', 'Therapist onboarding required');
    }
    if (
      !profile.dsaAcceptedAt ||
      !profile.crisisResponsibilitiesAcceptedAt ||
      !profile.emergencyStatementAcceptedAt
    ) {
      throw new ApiError('FORBIDDEN', 'Therapist acknowledgements required');
    }
    if (profile.verificationStatus !== 'verified' && profile.verificationStatus !== 'expired_grace') {
      throw new ApiError('FORBIDDEN', 'Therapist verification pending');
    }
  }
}
