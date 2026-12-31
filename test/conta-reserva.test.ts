import { describe, expect, it } from 'vitest';
import { readFileSync } from 'node:fs';

describe('item 5089: conta reserva da IA do Jarvis', () => {
  const fonte = readFileSync('packages/core/src/maestro/cerebro.ts', 'utf8');
  it('só troca de conta sem saldo ou com chave recusada', () => {
    const regra = /const contaSemUso[^\n]*/.exec(fonte)?.[0] ?? '';
    expect(regra).toContain('401');
    expect(regra).toContain('credit balance');
    expect(regra).not.toContain('429');
  });
});
