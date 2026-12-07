"""Gera as figuras de forma de onda do relatório (SVG) a partir de onda.ghw.

Lê o arquivo com o ghwdump (vem junto com o GHDL), então os estados das FSMs aparecem pelo nome.
Uso: python gerar_ondas.py <onda.ghw> <pasta_saida>
"""
import re
import subprocess
import sys
from pathlib import Path

FS_POR_NS = 1_000_000


def ler_hierarquia(ghw):
    """Retorna {caminho: [ids]} com ids do bit mais à esquerda (MSB) ao mais à direita."""
    texto = subprocess.run(['ghwdump', '-h', ghw], capture_output=True, text=True, check=True).stdout
    sinais, escopos = {}, []
    for linha in texto.splitlines():
        prof = len(linha) - len(linha.lstrip(' '))
        conteudo = linha.strip()
        escopo = re.match(r'^[\w-]+ (\w+):$', conteudo)
        sinal = re.match(r'^(?:signal|port-in|port-out|port-inout) (\w+):.*?#(\d+)(?:-#(\d+))?$', conteudo)
        if sinal:
            primeiro = int(sinal.group(2))
            ultimo = int(sinal.group(3) or primeiro)
            sinais['/'.join(escopos[:prof - 1] + [sinal.group(1)])] = list(range(primeiro, ultimo + 1))
        elif escopo and prof > 0:
            escopos = escopos[:prof - 1] + [escopo.group(1)]
    return sinais


def ler_valores(ghw):
    """Retorna [(tempo_ns, {id: valor})], um instantâneo por tempo (último delta)."""
    texto = subprocess.run(['ghwdump', '-s', ghw], capture_output=True, text=True, check=True).stdout
    instantes, atual, tempo = [], None, None
    for linha in texto.splitlines():
        if linha.startswith('Time is'):
            novo = int(linha.split()[2]) / FS_POR_NS
            if atual is not None and novo != tempo:
                instantes.append((tempo, atual))
            tempo, atual = novo, {}
        else:
            m = re.match(r'^#(\d+): (\S+)', linha)
            if m:
                atual[int(m.group(1))] = m.group(2).strip("'")
    instantes.append((tempo, atual))
    return instantes


def valor(ids, instante):
    bits = [instante[i] for i in ids]
    if len(bits) == 1:
        return bits[0].upper()
    texto = ''.join(bits)
    return f'{int(texto, 2):02X}' if set(texto) <= {'0', '1'} else texto


def segmentos(ids, instantes, t0, t1):
    """Lista de (inicio, fim, valor) dentro da janela [t0, t1], com valores iguais agrupados."""
    segs = []
    for k, (t, inst) in enumerate(instantes):
        fim = instantes[k + 1][0] if k + 1 < len(instantes) else t1
        ini, fim = max(t, t0), min(fim, t1)
        if ini >= fim:
            continue
        v = valor(ids, inst)
        if segs and segs[-1][2] == v:
            segs[-1] = (segs[-1][0], fim, v)
        else:
            segs.append((ini, fim, v))
    return segs


def desenhar(titulo, linhas, t0, t1, sinais, instantes, arquivo):
    """linhas: [(rótulo, caminho)]. Sinais de 1 bit viram degraus; os demais, barramentos com texto."""
    esq, larg, alt, topo = 170, 920, 30, 40
    x = lambda t: esq + (t - t0) / (t1 - t0) * larg
    altura = topo + len(linhas) * alt + 30
    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{esq + larg + 20}" height="{altura}" '
           f'font-family="Consolas, monospace" font-size="12">',
           f'<rect width="100%" height="100%" fill="white"/>',
           f'<text x="10" y="20" font-size="14" font-weight="bold" font-family="Segoe UI, sans-serif">{titulo}</text>']

    passo = next(p for p in (25, 50, 100, 200, 500, 1000) if (t1 - t0) / p <= 12)
    t = (t0 // passo + 1) * passo if t0 % passo else t0
    while t <= t1:
        svg.append(f'<line x1="{x(t):.1f}" y1="{topo - 6}" x2="{x(t):.1f}" y2="{altura - 24}" stroke="#ddd"/>')
        svg.append(f'<text x="{x(t):.1f}" y="{altura - 8}" text-anchor="middle" fill="#555">{t:g} ns</text>')
        t += passo

    for n, (rotulo, caminho) in enumerate(linhas):
        y = topo + n * alt
        alto, baixo = y + 5, y + alt - 7
        svg.append(f'<text x="8" y="{y + alt / 2 + 4}">{rotulo}</text>')
        ids = sinais[caminho]
        segs = segmentos(ids, instantes, t0, t1)
        if len(ids) == 1 and rotulo not in ('UC', 'BC MSS') and all(v in '01UX' for _, _, v in segs):
            pontos = []
            for ini, fim, v in segs:
                yv = alto if v == '1' else baixo
                pontos += [f'{x(ini):.1f},{yv}', f'{x(fim):.1f},{yv}']
            svg.append(f'<polyline points="{" ".join(pontos)}" fill="none" stroke="#1565c0" stroke-width="1.5"/>')
        else:
            meio = (alto + baixo) / 2
            for ini, fim, v in segs:
                a, b = x(ini), x(fim)
                c = min(3, (b - a) / 2)
                cor = '#e8f5e9' if v not in ('00', '0') else '#fafafa'
                svg.append(f'<polygon points="{a:.1f},{meio} {a + c:.1f},{alto} {b - c:.1f},{alto} {b:.1f},{meio} '
                           f'{b - c:.1f},{baixo} {a + c:.1f},{baixo}" fill="{cor}" stroke="#2e7d32"/>')
                if (b - a) > len(v) * 7 + 4:
                    svg.append(f'<text x="{(a + b) / 2:.1f}" y="{meio + 4}" text-anchor="middle">{v}</text>')
    svg.append('</svg>')
    Path(arquivo).write_text('\n'.join(svg), encoding='utf-8')


def main():
    ghw, saida = sys.argv[1], Path(sys.argv[2])
    sinais, instantes = ler_hierarquia(ghw), ler_valores(ghw)
    tb, dut = 'tb_calculadora', 'tb_calculadora/dut'
    uc, bc = (f'{dut}/uc/estado', f'{dut}/mult/bc/estado')

    # verificação: o dado gravado na posição 0 deve ser 0x34 (confirma a ordem dos bits do GHW)
    gravado = [valor(sinais[f'{tb}/data_in'], inst) for _, inst in instantes]
    assert '34' in gravado, 'leitura do GHW inconsistente: 0x34 não encontrado em data_in'

    desenhar('Fase de programação (barramentos em hexadecimal)', [
        ('ck', f'{tb}/ck'), ('rst', f'{tb}/rst'), ('start', f'{tb}/start'), ('UC', uc),
        ('prog_mode', f'{tb}/prog_mode'), ('data_valid', f'{tb}/data_valid'), ('data_in', f'{tb}/data_in'),
        ('we', f'{dut}/we'), ('endereco', f'{dut}/endereco')],
        0, 1850, sinais, instantes, saida / 'onda_programacao.svg')

    linhas_mss = [
        ('ck', f'{tb}/ck'), ('UC', uc), ('addr_out', f'{tb}/addr_out'), ('rb', f'{dut}/rb'),
        ('start_mss', f'{dut}/start_mss'), ('BC MSS', bc), ('ar', f'{dut}/mult/bo/ar'),
        ('br', f'{dut}/mult/bo/br'), ('acc', f'{dut}/mult/bo/acc'), ('car', f'{dut}/mult/car'),
        ('cbr', f'{dut}/mult/cbr'), ('p', f'{dut}/p'), ('result', f'{tb}/result'),
        ('result_valid', f'{tb}/result_valid')]
    desenhar('Multiplicação longa: byte 0xFF, 15 x 15 = 225 (0xE1)', linhas_mss,
             3850, 5100, sinais, instantes, saida / 'onda_longa.svg')
    desenhar('Multiplicação com operando zero: byte 0x07, 0 x 7 = 0', linhas_mss,
             2800, 3225, sinais, instantes, saida / 'onda_zero.svg')


if __name__ == '__main__':
    main()
