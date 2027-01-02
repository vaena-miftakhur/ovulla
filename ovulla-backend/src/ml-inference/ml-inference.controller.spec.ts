import { Test, TestingModule } from '@nestjs/testing';
import { MlInferenceController } from './ml-inference.controller.js';

describe('MlInferenceController', () => {
  let controller: MlInferenceController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [MlInferenceController],
    }).compile();

    controller = module.get<MlInferenceController>(MlInferenceController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
