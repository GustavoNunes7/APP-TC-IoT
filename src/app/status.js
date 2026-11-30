import React, { useEffect } from "react";
import { View, Text, StyleSheet, BackHandler } from "react-native";
import { router, useLocalSearchParams } from "expo-router";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import colors from "../constants/colors";
import Header from "../components/Header";
import FadeIn from "../components/FadeIn";

export default function StatusScreen() {
  const insets = useSafeAreaInsets();
  const params = useLocalSearchParams();

  const token = Array.isArray(params.token) ? params.token[0] : params.token;
  const pedidoId = Array.isArray(params.pedidoId) ? params.pedidoId[0] : params.pedidoId;
  const nomeAluno = Array.isArray(params.nomeAluno) ? params.nomeAluno[0] : params.nomeAluno;
  const produtos = Array.isArray(params.produtos) ? params.produtos[0] : params.produtos;
  const autorizado = params.autorizado === "true";

  useEffect(() => {
    const backHandler = BackHandler.addEventListener("hardwareBackPress", () => true);
    const timer = setTimeout(() => router.replace("/"), 10000);

    return () => {
      clearTimeout(timer);
      backHandler.remove();
    };
  }, []);

  const tone = autorizado ? colors.success : colors.error;
  const toneSoft = autorizado ? colors.successSoft : colors.errorSoft;
  const digits = String(token || "").split("");

  return (
    <View style={styles.container}>
      <View style={[styles.glow, { backgroundColor: toneSoft }]} pointerEvents="none" />
      <View style={[styles.content, { paddingTop: insets.top + 16, paddingBottom: insets.bottom + 16 }]}>
        <FadeIn><Header /></FadeIn>

        <FadeIn delay={120} style={[styles.mainCard, { borderColor: tone }]}>
          <View style={[styles.statusIcon, { backgroundColor: tone }]}>
            <Text style={styles.statusIconText}>{autorizado ? "✓" : "!"}</Text>
          </View>
          <Text style={[styles.eyebrow, { color: tone }]}>
            {autorizado ? "RETIRADA AUTORIZADA" : "ACESSO NEGADO"}
          </Text>
          <Text style={styles.mainTitle}>
            {autorizado ? "Tudo certo!" : "Retirada não autorizada"}
          </Text>
          <Text style={styles.mainDescription}>
            {autorizado
              ? "A autorização foi confirmada. A máquina TechCampus recebeu a solicitação de liberação."
              : "Não foi possível autorizar este token. Procure um administrador."}
          </Text>

          {!!nomeAluno && (
            <View style={styles.studentBox}>
              <Text style={styles.studentLabel}>ALUNO</Text>
              <Text style={styles.studentName}>{nomeAluno}</Text>
            </View>
          )}

          {!!token && (
            <View style={styles.tokenRow}>
              {Array.from({ length: 6 }).map((_, i) => (
                <View key={i} style={[styles.tokenBox, { borderColor: tone }]}>
                  <Text style={styles.tokenDigit}>{digits[i] || "–"}</Text>
                </View>
              ))}
            </View>
          )}
          {!!pedidoId && <Text style={styles.orderText}>Pedido #{pedidoId}</Text>}
        </FadeIn>

        {!!produtos && (
          <FadeIn delay={220} style={styles.productsCard}>
            <Text style={styles.sectionTitle}>ITENS DO PEDIDO</Text>
            <Text style={styles.productsText}>{produtos}</Text>
          </FadeIn>
        )}

        <FadeIn delay={320} style={styles.returnNotice}>
          <Text style={styles.returnTitle}>Próxima retirada</Text>
          <Text style={styles.returnText}>
            Esta tela retornará automaticamente ao início em 10 segundos.
          </Text>
        </FadeIn>
        <Text style={styles.footer}>TechCampus IoT • SENAI</Text>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background },
  glow: {
    position: "absolute", top: -140, alignSelf: "center",
    width: 360, height: 360, borderRadius: 180,
  },
  content: { flex: 1, paddingHorizontal: 22, justifyContent: "center" },
  mainCard: {
    marginTop: 28, backgroundColor: colors.backgroundSecondary,
    borderRadius: 24, borderWidth: 1, padding: 22, alignItems: "center",
  },
  statusIcon: {
    width: 64, height: 64, borderRadius: 32,
    justifyContent: "center", alignItems: "center", marginBottom: 14,
  },
  statusIconText: { color: colors.white, fontSize: 34, fontWeight: "bold" },
  eyebrow: { fontSize: 11, fontWeight: "bold", letterSpacing: 3, marginBottom: 8 },
  mainTitle: {
    color: colors.text, fontSize: 24, fontWeight: "bold",
    textAlign: "center", marginBottom: 8,
  },
  mainDescription: {
    color: colors.textSecondary, fontSize: 13,
    textAlign: "center", lineHeight: 20,
  },
  studentBox: {
    width: "100%", marginTop: 18, padding: 14, borderRadius: 14,
    backgroundColor: colors.surface, alignItems: "center",
  },
  studentLabel: {
    color: colors.textMuted, fontSize: 10, fontWeight: "bold",
    letterSpacing: 2, marginBottom: 5,
  },
  studentName: {
    color: colors.text, fontSize: 17, fontWeight: "bold", textAlign: "center",
  },
  tokenRow: { flexDirection: "row", justifyContent: "center", gap: 7, marginTop: 18 },
  tokenBox: {
    width: 38, height: 46, borderRadius: 11, borderWidth: 1.5,
    backgroundColor: colors.background, justifyContent: "center", alignItems: "center",
  },
  tokenDigit: { color: colors.white, fontSize: 19, fontWeight: "bold" },
  orderText: { color: colors.textMuted, fontSize: 11, marginTop: 12 },
  productsCard: {
    marginTop: 14, backgroundColor: colors.surface, borderRadius: 18,
    borderWidth: 1, borderColor: colors.border, padding: 16,
  },
  sectionTitle: {
    color: colors.textSecondary, fontSize: 10,
    fontWeight: "bold", letterSpacing: 2, marginBottom: 8,
  },
  productsText: { color: colors.text, fontSize: 13, lineHeight: 20 },
  returnNotice: { marginTop: 14, alignItems: "center", padding: 14 },
  returnTitle: { color: colors.success, fontSize: 13, fontWeight: "bold" },
  returnText: {
    color: colors.textMuted, fontSize: 11, textAlign: "center",
    marginTop: 5, lineHeight: 17,
  },
  footer: {
    color: colors.textMuted, fontSize: 11,
    textAlign: "center", marginTop: 16, letterSpacing: 0.5,
  },
});
