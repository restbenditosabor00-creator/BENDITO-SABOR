// ============================================================
// CONFIGURACAO DO SUPABASE E LOGIN DA GESTAO - BENDITO SABOR
// ============================================================

const SUPABASE_URL = "https://xsrlxsfhcoquizfatvdw.supabase.co";
const SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inhzcmx4c2ZoY29xdWl6ZmF0dmR3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY0MDIyOTgsImV4cCI6MjExMTk3ODI5OH0.c1qXahPethL2JY9wMll5tcpbneOB9IndwaGNTka3zqQ";

// Usuario e senha de acesso a tela de Gestao (altere quando quiser)
const GESTAO_USUARIO = "admin";
const GESTAO_SENHA = "1234";

// Formas de pagamento disponiveis no Caixa
const FORMAS_PAGAMENTO = [
  "Dinheiro",
  "Pix",
  "Débito",
  "Crédito",
  "Vale-refeição",
  "Doação"
];

// Unidades padrao para o cadastro do cardapio
const UNIDADES_CARDAPIO = [
  "Unid",
  "Porção",
  "Fatia",
  "Prato",
  "Kg",
  "Lata",
  "Garrafa",
  "Copo",
  "Combo",
  "Marmita"
];

// Inicializa o cliente do Supabase
let db = null;
if (window.supabase && SUPABASE_URL.startsWith("http")) {
  db = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
}

// Formata numeros para Real brasileiro (R$ 0,00)
function formatarMoeda(valor) {
  return Number(valor || 0).toLocaleString("pt-BR", {
    style: "currency",
    currency: "BRL"
  });
}

// Formata percentual brasileiro (0,00%)
function formatarPct(valor) {
  return Number(valor || 0).toLocaleString("pt-BR", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  }) + "%";
}

// Formata hora ISO para padrao brasileiro
function formatarHora(iso) {
  if (!iso) return "";
  return new Date(iso).toLocaleTimeString("pt-BR", {
    hour: "2-digit",
    minute: "2-digit"
  });
}

// Formata YYYY-MM-DD para DD/MM/AAAA
function formatarDataBR(dataStr) {
  if (!dataStr) return "";
  const partes = dataStr.slice(0, 10).split("-");
  if (partes.length !== 3) return dataStr;
  return `${partes[2]}/${partes[1]}/${partes[0]}`;
}

// Retorna data local no formato YYYY-MM-DD
function hojeISO() {
  const d = new Date();
  const ano = d.getFullYear();
  const mes = String(d.getMonth() + 1).padStart(2, "0");
  const dia = String(d.getDate()).padStart(2, "0");
  return `${ano}-${mes}-${dia}`;
}

// Converte data local YYYY-MM-DD em intervalo UTC ISO
function intervaloDiaISO(dataStr) {
  const [ano, mes, dia] = dataStr.split("-").map(Number);
  const inicio = new Date(ano, mes - 1, dia, 0, 0, 0, 0).toISOString();
  const fim = new Date(ano, mes - 1, dia, 23, 59, 59, 999).toISOString();
  return { inicio, fim };
}

function intervaloPeriodoISO(dataIniStr, dataFimStr) {
  const [a1, m1, d1] = dataIniStr.split("-").map(Number);
  const [a2, m2, d2] = dataFimStr.split("-").map(Number);
  const inicio = new Date(a1, m1 - 1, d1, 0, 0, 0, 0).toISOString();
  const fim = new Date(a2, m2 - 1, d2, 23, 59, 59, 999).toISOString();
  return { inicio, fim };
}

function intervaloMesISO(anoMesStr) {
  const [ano, mes] = anoMesStr.split("-").map(Number);
  const inicio = new Date(ano, mes - 1, 1, 0, 0, 0, 0).toISOString();
  const fim = new Date(ano, mes, 0, 23, 59, 59, 999).toISOString();
  return { inicio, fim };
}

function nomeMesExtenso(anoMesStr) {
  const meses = [
    "janeiro", "fevereiro", "março", "abril", "maio", "junho",
    "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"
  ];
  const [ano, mes] = anoMesStr.split("-").map(Number);
  return `${meses[mes - 1] || ""} de ${ano}`;
}

function verificarConexao() {
  if (!db) {
    alert("Erro ao conectar com o Supabase. Verifique o arquivo config.js.");
    return false;
  }
  return true;
}
