import { Global, Module } from '@nestjs/common';
import { CONFIG } from '../../config/config';
import type { AppConfig } from '../../config/config';
import { AI_PROVIDER, HttpAiProvider, MockAiProvider, ProviderChain } from './ai.provider';
import { CryptoModule } from '../../common/crypto/crypto.module';
import { AiService } from './ai.service';
import { ChatService } from './chat.service';
import { RagService } from './rag.service';
import { RagIngestionService } from './rag-ingestion.service';
import { RagController } from './rag.controller';
import { ChatController } from './chat.controller';

/**
 * Test and development never call a paid provider: the deterministic mock is
 * injected. Deployed environments use Groq -> Cerebras -> OpenRouter in order.
 */
@Global()
@Module({
  imports: [CryptoModule],
  controllers: [ChatController, RagController],
  providers: [
    {
      provide: AI_PROVIDER,
      inject: [CONFIG],
      useFactory: (config: AppConfig) => {
        if (config.nodeEnv === 'test' || config.nodeEnv === 'development') {
          return new MockAiProvider();
        }
        const providers = [];
        if (config.aiGroqApiKey) {
          providers.push(
            new HttpAiProvider({
              name: 'groq',
              url: 'https://api.groq.com/openai/v1/chat/completions',
              apiKey: config.aiGroqApiKey,
              model: 'llama-3.1-8b-instant',
            }),
          );
        }
        if (config.aiCerebrasApiKey) {
          providers.push(
            new HttpAiProvider({
              name: 'cerebras',
              url: 'https://api.cerebras.ai/v1/chat/completions',
              apiKey: config.aiCerebrasApiKey,
              model: 'llama-3.1-8b-instant',
            }),
          );
        }
        if (config.aiOpenRouterApiKey) {
          providers.push(
            new HttpAiProvider({
              name: 'openrouter',
              url: 'https://openrouter.ai/api/v1/chat/completions',
              apiKey: config.aiOpenRouterApiKey,
              model: 'meta-llama/llama-3.1-8b-instruct',
            }),
          );
        }
        return new ProviderChain(providers);
      },
    },
    AiService,
    ChatService,
    RagService,
    RagIngestionService,
  ],
  exports: [AiService, ChatService, RagService, RagIngestionService, AI_PROVIDER],
})
export class AiModule {}
