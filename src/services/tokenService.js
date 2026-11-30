
import apiRequest from "./api";

/**
 * Valida o token e solicita a liberação da máquina IoT.
 *
 * Fluxo:
 * 1. Valida o token em /api/iot/validar.
 * 2. Se for válido, solicita autorização em /api/iot/autorizar.
 * 3. O servidor registra o comando para o ESP8266.
 */
export async function validarToken(token) {
  const tokenLimpo = String(token || "").trim();

  if (!/^\d{6}$/.test(tokenLimpo)) {
    throw new Error("O token deve conter exatamente 6 números.");
  }

  // ETAPA 1: Validar o token
  const validacao = await apiRequest("/api/iot/validar", {
    method: "POST",
    body: JSON.stringify({ token: tokenLimpo }),
  });

  if (validacao?.valido !== true) {
    return {
      autorizado: false,
      mensagem:
        validacao?.erro || "Token inválido ou não autorizado.",
      token: tokenLimpo,
      data: validacao,
    };
  }

  // ETAPA 2: Solicitar autorização da máquina
  const autorizacao = await apiRequest("/api/iot/autorizar", {
    method: "POST",
    body: JSON.stringify({ token: tokenLimpo }),
  });

  if (autorizacao?.autorizado !== true) {
    return {
      autorizado: false,
      mensagem:
        autorizacao?.mensagem ||
        autorizacao?.erro ||
        "Token validado, mas a máquina não foi autorizada.",
      token: tokenLimpo,
      pedidoId: validacao?.pedidoId ?? null,
      produtos: validacao?.produtos ?? "",
      nomeAluno:
        validacao?.nomeAluno ??
        validacao?.nome_aluno ??
        "",
      data: {
        validacao,
        autorizacao,
      },
    };
  }

  // ETAPA 3: Retornar o resultado para o APP
  return {
    autorizado: true,
    mensagem:
      autorizacao?.mensagem ||
      "Token validado! Máquina autorizada.",
    token: tokenLimpo,
    pedidoId:
      autorizacao?.pedidoId ??
      validacao?.pedidoId ??
      null,
    comandoId: autorizacao?.comandoId ?? null,
    produtos:
      validacao?.produtos ??
      autorizacao?.produtos ??
      "",
    nomeAluno:
      validacao?.nomeAluno ??
      validacao?.nome_aluno ??
      autorizacao?.nomeAluno ??
      autorizacao?.nome_aluno ??
      "",
    expiraEm: validacao?.expiraEm ?? null,
    data: {
      validacao,
      autorizacao,
    },
  };
}

export default { validarToken };

