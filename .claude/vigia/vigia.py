import json
import os
import sys
import tempfile
import time
from datetime import datetime
from pathlib import Path

LIMIAR_PADRAO = 95.0
LIMIAR_AGENTE_PADRAO = 85.0
MARGEM_DEPOIS_DO_RESET_S = 90
ESPERA_MAXIMA_PADRAO_S = 604890
# Leitura velha demais não serve para liberar sub-sessão: o uso pode ter subido sem ninguém gravar.
VALIDADE_PARA_AGENTE_S = 6 * 3600

PASTA = Path(__file__).resolve().parent


def epoch(valor):
    segundos = None
    if isinstance(valor, bool):
        return None
    if isinstance(valor, (int, float)):
        segundos = int(valor)
    elif isinstance(valor, str):
        try:
            segundos = int(valor)
        except ValueError:
            try:
                segundos = int(datetime.fromisoformat(valor.replace("Z", "+00:00")).timestamp())
            except ValueError:
                return None
    # Valor em milissegundos por engano travaria por décadas.
    if segundos is not None and segundos > 100_000_000_000:
        segundos //= 1000
    return segundos


def janela(dados):
    if not isinstance(dados, dict):
        return None
    percentual = dados.get("used_percentage", dados.get("percentual", dados.get("percentUsed")))
    reseta_em = epoch(dados.get("resets_at", dados.get("reseta_em", dados.get("resetsAt"))))
    if isinstance(percentual, bool) or not isinstance(percentual, (int, float)) or reseta_em is None:
        return None
    return {"percentual": float(percentual), "reseta_em": reseta_em}


def uso_do_app(dados):
    """Converte a resposta de uso do app desktop (plan.windows) para o formato do uso.json."""
    plano = dados.get("plan", dados) if isinstance(dados, dict) else None
    janelas = plano.get("windows") if isinstance(plano, dict) else None
    if not isinstance(janelas, list):
        return None
    cinco = semanal = None
    for j in janelas:
        if not isinstance(j, dict):
            continue
        rotulo = str(j.get("label", "")).lower()
        lida = janela(j)
        if lida is None:
            continue
        if "5-hour" in rotulo or "5 h" in rotulo:
            cinco = lida
        elif "weekly" in rotulo and "all models" in rotulo:
            semanal = lida
        elif "weekly" in rotulo and semanal is None:
            semanal = lida
    if cinco is None and semanal is None:
        return None
    return {"cinco_horas": cinco, "semanal": semanal}


def decidir_espera(uso, agora, limiar, limiar_semanal=None):
    if not uso:
        return None
    maior = None
    for nome, chave, limite in (
        ("5 h", "cinco_horas", limiar),
        ("semanal", "semanal", limiar if limiar_semanal is None else limiar_semanal),
    ):
        j = uso.get(chave)
        if not j or j["percentual"] < limite:
            continue
        libera_em = j["reseta_em"] + MARGEM_DEPOIS_DO_RESET_S
        if agora >= libera_em:
            continue
        segundos = libera_em - agora
        if maior is None or segundos > maior[0]:
            maior = (segundos, f"limite {nome} em {j['percentual']:.1f}%, reset {data_hora(j['reseta_em'])}")
    return maior


def abre_subagente(entrada):
    try:
        dados = json.loads(entrada)
    except (ValueError, TypeError):
        return False
    return isinstance(dados, dict) and dados.get("tool_name") in ("Agent", "Task")


def arquivo(nome, pasta=None):
    return (pasta or PASTA) / nome


# Grava e renomeia para o hook nunca ler o arquivo pela metade.
def gravar_json(nome, dados, pasta=None):
    destino = arquivo(nome, pasta)
    texto = json.dumps(dados, ensure_ascii=False)
    try:
        fd, tmp = tempfile.mkstemp(dir=destino.parent, suffix=".tmp")
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(texto)
        os.replace(tmp, destino)
    except OSError:
        try:
            destino.write_text(texto, encoding="utf-8")
        except OSError:
            pass


def ler_json(nome, pasta=None):
    try:
        return json.loads(arquivo(nome, pasta).read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None


def ler_uso(pasta=None):
    dados = ler_json("uso.json", pasta)
    if not isinstance(dados, dict):
        return None
    return {
        "atualizado_em": int(dados.get("atualizado_em") or 0),
        "cinco_horas": janela(dados.get("cinco_horas")),
        "semanal": janela(dados.get("semanal")),
    }


def gravar_uso(uso, pasta=None):
    gravar_json("uso.json", uso, pasta)


def ler_pausa(agora, pasta=None):
    dados = ler_json("pausa.json", pasta)
    if not isinstance(dados, dict):
        return None
    ate = dados.get("ate")
    if not isinstance(ate, (int, float)) or int(ate) <= agora:
        return None
    return {"ate": int(ate), "motivo": str(dados.get("motivo", ""))}


def apagar_pausa(pasta=None):
    try:
        arquivo("pausa.json", pasta).unlink(missing_ok=True)
    except OSError:
        pass


# Falha de log nunca pode travar o trabalho.
def registrar(texto, pasta=None):
    try:
        f = arquivo("historico.log", pasta)
        with f.open("a", encoding="utf-8") as saida:
            saida.write(f"{datetime.now():%Y-%m-%d %H:%M:%S} {texto}\n")
        if f.stat().st_size > 200_000:
            linhas = f.read_text(encoding="utf-8").splitlines()[-1000:]
            f.write_text("\n".join(linhas) + "\n", encoding="utf-8")
    except OSError:
        pass


def env_float(nome, padrao):
    try:
        return float(os.environ.get(nome, ""))
    except ValueError:
        return padrao


def limiar():
    return env_float("VIGIA_LIMIAR", LIMIAR_PADRAO)


def limiar_agente():
    return env_float("VIGIA_LIMIAR_AGENTE", LIMIAR_AGENTE_PADRAO)


def espera_maxima():
    try:
        return int(os.environ.get("VIGIA_ESPERA_MAXIMA", ""))
    except ValueError:
        return ESPERA_MAXIMA_PADRAO_S


def agora_s():
    return int(time.time())


def data_hora(ep):
    return datetime.fromtimestamp(ep).strftime("%d/%m %H:%M")


def resumo(uso):
    def j(nome, x):
        return f"{nome} --" if not x else f"{nome} {x['percentual']:.1f}% (reset {data_hora(x['reseta_em'])})"

    return f"{j('5h', uso.get('cinco_horas'))} | {j('semana', uso.get('semanal'))}"


def linha_de_status(uso, pausa, contexto, agora):
    partes = []
    if pausa:
        partes.append(f"PAUSADO ate {data_hora(pausa['ate'])}")
    if not uso:
        partes.append("vigia: sem dados de limite")
    else:
        for nome, chave in (("5h", "cinco_horas"), ("semana", "semanal")):
            j = uso.get(chave)
            if not j or agora >= j["reseta_em"]:
                partes.append(f"{nome} --")
            else:
                partes.append(f"{nome} {round(j['percentual'])}% (reset {data_hora(j['reseta_em'])})")
    if isinstance(contexto, (int, float)) and not isinstance(contexto, bool):
        partes.append(f"ctx {round(contexto)}%")
    return " | ".join(partes)


def ler_entrada():
    try:
        return sys.stdin.read()
    except (OSError, ValueError):
        return ""


def guardar_leitura(cinco, semanal, agora, pasta=None):
    antigo = ler_uso(pasta)
    novo = {
        "atualizado_em": agora,
        "cinco_horas": cinco or (antigo or {}).get("cinco_horas"),
        "semanal": semanal or (antigo or {}).get("semanal"),
    }
    if not antigo or antigo["cinco_horas"] != novo["cinco_horas"] or antigo["semanal"] != novo["semanal"]:
        registrar(f"leitura {resumo(novo)}", pasta)
    gravar_uso(novo, pasta)
    return novo


def modo_statusline():
    try:
        dados = json.loads(ler_entrada())
    except ValueError:
        dados = None
    agora = agora_s()
    uso = ler_uso()
    contexto = None
    if isinstance(dados, dict):
        limites = dados.get("rate_limits") or {}
        cinco, semanal = janela(limites.get("five_hour")), janela(limites.get("seven_day"))
        if cinco or semanal:
            uso = guardar_leitura(cinco, semanal, agora)
        contexto = (dados.get("context_window") or {}).get("used_percentage")
    sys.stdout.write(linha_de_status(uso, ler_pausa(agora), contexto, agora))
    return 0


def modo_atualizar():
    """Recebe no stdin o JSON de uso lido do app desktop e grava o uso.json."""
    try:
        dados = json.loads(ler_entrada())
    except ValueError:
        print("vigia: entrada nao e JSON", file=sys.stderr)
        return 65
    lido = uso_do_app(dados)
    if lido is None:
        print("vigia: JSON sem janelas de uso", file=sys.stderr)
        return 65
    uso = guardar_leitura(lido["cinco_horas"], lido["semanal"], agora_s())
    print(f"vigia: uso gravado - {resumo(uso)}")
    return 0


def modo_pre():
    abre_filha = abre_subagente(ler_entrada())
    agora = agora_s()
    try:
        arquivo("ultimo_pre.txt").write_text(str(agora), encoding="utf-8")
    except OSError:
        pass
    uso = ler_uso()
    if abre_filha and (not uso or agora - uso["atualizado_em"] > VALIDADE_PARA_AGENTE_S):
        print("vigia: leitura de uso ausente ou velha; atualize o uso.json (modo atualizar) e repita.",
              file=sys.stderr)
        return 2
    espera = decidir_espera(uso, agora, limiar_agente() if abre_filha else limiar(), limiar())
    if espera is None:
        return 0
    segundos, motivo = espera
    dormir = min(segundos, espera_maxima())
    registrar(f"pausa de {dormir}s: {motivo}")
    gravar_json("pausa.json", {"ate": agora + dormir, "motivo": motivo})
    time.sleep(dormir)
    apagar_pausa()
    if dormir == segundos:
        registrar("retomada")
        return 0
    print(f"vigia: {motivo}. A espera continua: repita a mesma chamada.", file=sys.stderr)
    return 2


def modo_status():
    agora = agora_s()
    uso = ler_uso()
    print(f"pasta: {PASTA}")
    print("uso: sem dados" if not uso else f"uso: {resumo(uso)} (lido em {data_hora(uso['atualizado_em'])})")
    pausa = ler_pausa(agora)
    print("pausa: nao" if not pausa else f"pausa: ate {data_hora(pausa['ate'])} - {pausa['motivo']}")
    espera = decidir_espera(uso, agora, limiar())
    try:
        ultimo = int(arquivo("ultimo_pre.txt").read_text(encoding="utf-8"))
        print(f"hook: ultima chamada {data_hora(ultimo)} (ha {agora - ultimo}s)")
    except (OSError, ValueError):
        print("hook: nunca chamado")
    print(f"gate: livre (limiar {limiar()}%; sub-sessao {limiar_agente()}% na janela de 5 h)"
          if espera is None else f"gate: seguraria {espera[0]}s - {espera[1]}")
    log = arquivo("historico.log")
    if log.exists():
        print("historico (ultimas 5):")
        for linha in log.read_text(encoding="utf-8").splitlines()[-5:]:
            print(f"  {linha}")
    return 0


def modo_teste():
    falhas = []
    total = 0

    def confere(nome, ok):
        nonlocal total
        total += 1
        if not ok:
            falhas.append(nome)
            print(f"FALHA: {nome}")

    reset = 1738425600
    limites = {"five_hour": {"used_percentage": 23.5, "resets_at": reset},
               "seven_day": {"used_percentage": 41.2, "resets_at": 1738857600}}
    cinco, semanal = janela(limites["five_hour"]), janela(limites["seven_day"])
    confere("le five_hour", cinco == {"percentual": 23.5, "reseta_em": reset})
    confere("le seven_day", semanal and semanal["percentual"] == 41.2)
    confere("abaixo do limiar libera",
            decidir_espera({"cinco_horas": cinco, "semanal": semanal}, reset - 600, 95) is None)

    alto = {"percentual": 96.0, "reseta_em": reset}
    e = decidir_espera({"cinco_horas": alto}, reset - 600, 95)
    confere("acima do limiar segura ate o reset + margem", e and e[0] == 600 + MARGEM_DEPOIS_DO_RESET_S)
    confere("depois do reset libera",
            decidir_espera({"cinco_horas": alto}, reset + MARGEM_DEPOIS_DO_RESET_S, 95) is None)
    confere("exatamente no limiar segura",
            decidir_espera({"semanal": {"percentual": 95.0, "reseta_em": reset}}, reset - 10, 95) is not None)
    semanal_alto = {"percentual": 97.0, "reseta_em": reset + 86400}
    e2 = decidir_espera({"cinco_horas": alto, "semanal": semanal_alto}, reset - 600, 95)
    confere("as duas altas: vale a espera maior",
            e2 and e2[0] == 86400 + 600 + MARGEM_DEPOIS_DO_RESET_S and "semanal" in e2[1])

    confere("epoch em milissegundos vira segundos",
            janela({"used_percentage": 1, "resets_at": reset * 1000})["reseta_em"] == reset)
    confere("epoch em ISO", janela({"used_percentage": 1, "resets_at": "2025-02-01T16:00:00Z"})["reseta_em"] == reset)

    app = {"plan": {"windows": [
        {"label": "5-hour limit", "percentUsed": 7, "resetsAt": "2025-02-01T16:00:00.360Z"},
        {"label": "Weekly · all models", "percentUsed": 17, "resetsAt": "2025-02-01T16:00:00Z"},
        {"label": "Weekly · Opus", "percentUsed": 50, "resetsAt": "2025-02-01T16:00:00Z"},
    ]}}
    lido = uso_do_app(app)
    confere("le o uso do app desktop", lido and lido["cinco_horas"]["percentual"] == 7
            and lido["semanal"]["percentual"] == 17 and lido["semanal"]["reseta_em"] == reset)
    confere("app sem janelas nao vale", uso_do_app({"plan": {"status": "unavailable"}}) is None)

    with tempfile.TemporaryDirectory() as t:
        p = Path(t)
        guardar_leitura(alto, semanal_alto, 5, p)
        u = ler_uso(p)
        confere("grava e le uso.json", u and u["cinco_horas"] == alto and u["atualizado_em"] == 5)
        gravar_json("pausa.json", {"ate": 2000, "motivo": "x"}, p)
        confere("pausa futura aparece", (ler_pausa(1000, p) or {}).get("ate") == 2000)
        confere("pausa vencida some", ler_pausa(3000, p) is None)
        confere("historico grava", "leitura" in arquivo("historico.log", p).read_text(encoding="utf-8"))
        gravar_json("a.json", {"x": 1}, p)
        gravar_json("a.json", {"x": 2}, p)
        confere("gravacao atomica sobrescreve", ler_json("a.json", p) == {"x": 2})
        confere("sem sobra de .tmp", not list(p.glob("*.tmp")))

    confere("abrir sub-sessao e detectado", abre_subagente('{"tool_name":"Agent","tool_input":{}}'))
    confere("outra ferramenta nao e sub-sessao", not abre_subagente('{"tool_name":"Bash"}') and not abre_subagente(""))
    noventa = {"cinco_horas": {"percentual": 90.0, "reseta_em": reset}}
    confere("90% segura sub-sessao (85)", decidir_espera(noventa, reset - 600, 85) is not None)
    confere("90% libera ferramenta comum (95)", decidir_espera(noventa, reset - 600, 95) is None)
    s90 = {"semanal": {"percentual": 90.0, "reseta_em": reset}}
    confere("semanal 90% libera sub-sessao (85 so na 5 h)", decidir_espera(s90, reset - 600, 85, 95) is None)
    s96 = {"semanal": {"percentual": 96.0, "reseta_em": reset}}
    confere("semanal 96% segura sub-sessao", decidir_espera(s96, reset - 600, 85, 95) is not None)

    confere("status sem dados", "sem dados" in linha_de_status(None, None, None, reset))
    confere("status com dados",
            "5h 96%" in linha_de_status({"cinco_horas": alto, "semanal": semanal_alto}, None, 40, reset - 600))

    print(f"vigia teste: OK ({total}/{total})" if not falhas else f"vigia teste: {len(falhas)} falha(s) de {total}")
    return 0 if not falhas else 1


def main():
    if hasattr(sys.stdin, "reconfigure"):
        sys.stdin.reconfigure(encoding="utf-8")
        sys.stdout.reconfigure(encoding="utf-8")
    modo = sys.argv[1] if len(sys.argv) > 1 else "status"
    modos = {"statusline": modo_statusline, "pre": modo_pre, "status": modo_status,
             "teste": modo_teste, "atualizar": modo_atualizar}
    if modo not in modos:
        print(f'vigia: modo desconhecido "{modo}" ({", ".join(modos)})', file=sys.stderr)
        return 64
    return modos[modo]()


if __name__ == "__main__":
    sys.exit(main())
