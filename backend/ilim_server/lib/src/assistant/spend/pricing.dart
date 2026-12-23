/// Sağlayıcı fiyatı ve maliyet formülü (ADR 0022 §8; ADR 0024 §6).
///
/// Tutarlar nano-USD tamsayıdır (1 USD = 1e9): 1,50 USD/MTok = token başına
/// 1.500 nano-USD. Kalıcı kayıt mikro-USD'dir ([nanoToMicroCeil]).
library;

/// Gemini yanıtındaki `usageMetadata` sayıları. `totalTokenCount` bilerek
/// yoktur: düşünme token'ı iki kez sayılmasın. OpenAI uyumlu sağlayıcıda
/// `usage.prompt_tokens` → [promptTokens], `usage.completion_tokens` →
/// [candidatesTokens] (düşünme ayrıca sayılmaz; tamamlama sayısının içindedir).
/// Anthropic'te `usage.input_tokens` (önbelleğe girmeyen girdi) →
/// [promptTokens], `cache_creation_input_tokens` → [cacheWriteTokens],
/// `cache_read_input_tokens` → [cacheReadTokens], `output_tokens` →
/// [candidatesTokens] (düşünme bunun içindedir). Üç girdi sayısı ayrıktır;
/// birbirinin içinde sayılmaz.
final class TokenUsage {
  /// Bir kullanım oluşturur. Eksi değer kabul edilmez.
  TokenUsage({
    required this.promptTokens,
    required this.candidatesTokens,
    this.thoughtsTokens = 0,
    this.toolUsePromptTokens = 0,
    this.cacheWriteTokens = 0,
    this.cacheReadTokens = 0,
  }) {
    if ([
      promptTokens,
      candidatesTokens,
      thoughtsTokens,
      toolUsePromptTokens,
      cacheWriteTokens,
      cacheReadTokens,
    ].any((v) => v < 0)) {
      throw ArgumentError('token sayısı eksi olamaz');
    }
  }

  /// `promptTokenCount`.
  final int promptTokens;

  /// `candidatesTokenCount`.
  final int candidatesTokens;

  /// `thoughtsTokenCount`.
  final int thoughtsTokens;

  /// `toolUsePromptTokenCount` (araç tanımlamadığımız için beklenmez).
  final int toolUsePromptTokens;

  /// `cache_creation_input_tokens`: istem önbelleğine yazılan girdi
  /// (Anthropic; önbellek yazma fiyatıyla sayılır).
  final int cacheWriteTokens;

  /// `cache_read_input_tokens`: istem önbelleğinden okunan girdi
  /// (Anthropic; önbellek okuma fiyatıyla sayılır).
  final int cacheReadTokens;

  /// Çıktı fiyatıyla sayılan token: yanıt + düşünme.
  int get billedOutputTokens => candidatesTokens + thoughtsTokens;

  /// Girdi fiyatıyla sayılan token (önbellek yazma ve okuma hariç).
  int get billedInputTokens => promptTokens + toolUsePromptTokens;

  /// İstem önbelleğine yazılan ve oradan okunan girdi.
  int get cachedInputTokens => cacheWriteTokens + cacheReadTokens;

  /// Bütün girdi token'ları (token sayaçları için; fiyat ayrı hesaplanır).
  int get totalInputTokens => billedInputTokens + cachedInputTokens;
}

/// Model fiyatı.
final class ModelPricing {
  /// Bir fiyat oluşturur.
  const ModelPricing({
    required this.inputNanoUsdPerToken,
    required this.outputNanoUsdPerToken,
    int? cacheWriteNanoUsdPerToken,
    int? cacheReadNanoUsdPerToken,
  }) : cacheWriteNanoUsdPerToken =
           cacheWriteNanoUsdPerToken ?? inputNanoUsdPerToken,
       cacheReadNanoUsdPerToken =
           cacheReadNanoUsdPerToken ?? inputNanoUsdPerToken;

  /// Gemini API ücretli, Standard: 1,50 / 7,50 USD/MTok (ADR 0022 §8).
  static const ModelPricing geminiStandard = ModelPricing(
    inputNanoUsdPerToken: 1500,
    outputNanoUsdPerToken: 7500,
  );

  /// Claude Haiku 5.5, istem en çok 100.000 token (ADR 0026): girdi 0,10,
  /// çıktı 0,50, 5 dk önbellek yazma 0,125, önbellek okuma 0,01 USD/MTok.
  /// Daha uzun istem daha pahalı tarifededir; Rehber istemi bunun çok
  /// altındadır (`anthropic_provider_test` sabitler).
  static const ModelPricing claudeHaiku55 = ModelPricing(
    inputNanoUsdPerToken: 100,
    outputNanoUsdPerToken: 500,
    cacheWriteNanoUsdPerToken: 125,
    cacheReadNanoUsdPerToken: 10,
  );

  /// Sahte sağlayıcı: maliyet yok.
  static const ModelPricing free = ModelPricing(
    inputNanoUsdPerToken: 0,
    outputNanoUsdPerToken: 0,
  );

  /// Kendi sunucumuzda çalışan açık model (ADR 0025): token fiyatı yok;
  /// maliyet GPU kirasıdır ve token başına sayılmaz. İstek sayısı sınırları,
  /// eşzamanlılık, devre kesici ve süre sınırları yine geçerlidir.
  static const ModelPricing selfHosted = ModelPricing(
    inputNanoUsdPerToken: 0,
    outputNanoUsdPerToken: 0,
  );

  /// Sağlayıcı kimliğine göre fiyat tablosu. Tanınmayan kimlik (ve mevcut
  /// davranışı korumak için sahte sağlayıcı) tutucu tarafta Gemini ücretli
  /// fiyatıyla sayılır.
  static ModelPricing forProvider(String providerId) => switch (providerId) {
    'selfhosted' => selfHosted,
    'anthropic' => claudeHaiku55,
    _ => geminiStandard,
  };

  /// Girdi token fiyatı (nano-USD).
  final int inputNanoUsdPerToken;

  /// Çıktı (yanıt + düşünme) token fiyatı (nano-USD).
  final int outputNanoUsdPerToken;

  /// İstem önbelleğine yazılan token'ın fiyatı (nano-USD); verilmediyse
  /// girdi fiyatı.
  final int cacheWriteNanoUsdPerToken;

  /// İstem önbelleğinden okunan token'ın fiyatı (nano-USD); verilmediyse
  /// girdi fiyatı.
  final int cacheReadNanoUsdPerToken;

  /// Gerçek maliyet: `prompt × girdi + (candidates + thoughts) × çıktı`
  /// (+ beklenmeyen araç girdi token'ı girdi fiyatıyla; + önbellek yazma ve
  /// okuma kendi fiyatlarıyla).
  int cost(TokenUsage usage) =>
      usage.billedInputTokens * inputNanoUsdPerToken +
      usage.cacheWriteTokens * cacheWriteNanoUsdPerToken +
      usage.cacheReadTokens * cacheReadNanoUsdPerToken +
      usage.billedOutputTokens * outputNanoUsdPerToken;

  /// En kötü durum rezervasyonu: girdi tahmini × girdi + en çok çıktı ×
  /// çıktı. Önbellek yazma girdiden pahalıysa bütün girdi o fiyatla
  /// sayılır (bütün istem önbelleğe yazılabilir).
  int reservation({
    required int inputTokenEstimate,
    required int maxOutputTokens,
  }) =>
      inputTokenEstimate *
          (cacheWriteNanoUsdPerToken > inputNanoUsdPerToken
              ? cacheWriteNanoUsdPerToken
              : inputNanoUsdPerToken) +
      maxOutputTokens * outputNanoUsdPerToken;
}

/// En çok çıktı token'ı (düşünme + yanıt); sabit üst sınır (ADR 0024 §6).
const int kMaxOutputTokens = 1024;

/// İstem metninden tutucu girdi token tahmini: UTF-8 bayt sayısı. Bir token
/// en az bir bayttır; tahmin gerçek sayının altına düşmez.
int conservativeInputTokenEstimate(Iterable<int> utf8Lengths) =>
    utf8Lengths.fold(0, (sum, v) => sum + v);

/// Nano-USD → mikro-USD, yukarı yuvarlanır (tutucu).
int nanoToMicroCeil(int nano) => nano <= 0 ? 0 : (nano + 999) ~/ 1000;
