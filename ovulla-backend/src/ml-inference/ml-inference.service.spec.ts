import { Test, TestingModule } from '@nestjs/testing';
import { MlInferenceService } from './ml-inference.service.js';

describe('MlInferenceService', () => {
  let service: MlInferenceService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [MlInferenceService],
    }).compile();

    service = module.get<MlInferenceService>(MlInferenceService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
