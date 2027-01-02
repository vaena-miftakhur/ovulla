import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { MlInferenceModel } from './entities/ml-inference.entity.js';
import { MlInferenceController } from './ml-inference.controller.js';
import { MlInferenceService } from './ml-inference.service.js';

@Module({
  imports: [TypeOrmModule.forFeature([MlInferenceModel])],
  controllers: [MlInferenceController],
  providers: [MlInferenceService],
  exports: [MlInferenceService],
})
export class MlInferenceModule {}
