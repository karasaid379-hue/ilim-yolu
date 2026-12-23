BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "assistant_daily_usage" (
    "id" bigserial PRIMARY KEY,
    "day" timestamp without time zone NOT NULL,
    "providerId" text NOT NULL,
    "modelId" text NOT NULL,
    "tier" text NOT NULL,
    "status" text NOT NULL,
    "requestCount" bigint NOT NULL DEFAULT 0,
    "providerCalls" bigint NOT NULL DEFAULT 0,
    "promptTokens" bigint NOT NULL DEFAULT 0,
    "candidatesTokens" bigint NOT NULL DEFAULT 0,
    "thoughtsTokens" bigint NOT NULL DEFAULT 0,
    "reservedMicroUsd" bigint NOT NULL DEFAULT 0,
    "chargedMicroUsd" bigint NOT NULL DEFAULT 0,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "assistant_daily_usage_key_idx" ON "assistant_daily_usage" USING btree ("day", "providerId", "modelId", "tier", "status");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "assistant_feedback_daily" (
    "id" bigserial PRIMARY KEY,
    "day" timestamp without time zone NOT NULL,
    "providerId" text NOT NULL,
    "modelId" text NOT NULL,
    "promptVersion" text NOT NULL,
    "intentSchemaVersion" bigint NOT NULL,
    "intentKind" text NOT NULL,
    "intentJson" text NOT NULL,
    "reportCount" bigint NOT NULL DEFAULT 0
);

-- Indexes
CREATE UNIQUE INDEX "assistant_feedback_daily_key_idx" ON "assistant_feedback_daily" USING btree ("day", "providerId", "modelId", "promptVersion", "intentSchemaVersion", "intentJson");


--
-- SEED (elle taşındı, b0-v1 ile aynı; satır varsa dokunmaz): app_version_policy ilk satırı
-- İdempotent: aynı satır varsa dokunmaz (benzersiz indeks "singletonKey").
-- İlk değerler: en düşük desteklenen 1.0.0, en yeni 1.0.0, bakım kapalı.
--
INSERT INTO "app_version_policy"
    ("singletonKey", "minimumSupportedAppVersion", "latestAppVersion", "maintenance", "updatedAt")
    VALUES ('active', '1.0.0', '1.0.0', false, CURRENT_TIMESTAMP)
    ON CONFLICT ("singletonKey") DO NOTHING;

--
-- MIGRATION VERSION FOR ilim
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('ilim', '20261219052503063-b5-v1', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219052503063-b5-v1', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
