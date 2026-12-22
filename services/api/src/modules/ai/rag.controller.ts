import { Body, Controller, Delete, Param, ParseUUIDPipe, Post } from '@nestjs/common';
import { IsOptional, IsString, IsUrl, MaxLength } from 'class-validator';
import { Roles } from '../../common/decorators/roles.decorator';
import { RagIngestionService } from './rag-ingestion.service';

class RagIngestDto {
  @IsString() title!: string;
  @IsString() publisher!: string;
  @IsUrl({ require_protocol: true, protocols: ['https'] }) url!: string;
  @IsString() domain!: string;
  @IsOptional() @IsString() region?: string;
  @IsOptional() @IsString() publicationDate?: string;
  @IsString() reviewedAt!: string;
  @IsOptional() @IsString() license?: string;
  @IsString() @MaxLength(100) indexVersion!: string;
  @IsString() @MaxLength(100000) text!: string;
}

@Controller('v1/admin/rag')
@Roles('safety_team')
export class RagController {
  constructor(private readonly ingestion: RagIngestionService) {}

  @Post('sources')
  addSource(@Body() dto: RagIngestDto) {
    return this.ingestion.addApprovedSource(
      {
        title: dto.title,
        publisher: dto.publisher,
        url: dto.url,
        domain: dto.domain,
        region: dto.region,
        publicationDate: dto.publicationDate,
        reviewedAt: dto.reviewedAt,
        license: dto.license,
      },
      dto.indexVersion,
      dto.text,
    );
  }

  @Delete('sources/:id')
  revokeSource(@Param('id', new ParseUUIDPipe()) id: string) {
    return this.ingestion.revokeSource(id);
  }
}
