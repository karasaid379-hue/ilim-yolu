BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "assistant_spend_watermark" (
    "id" bigserial PRIMARY KEY,
    "day" timestamp without time zone NOT NULL,
    "providerId" text NOT NULL,
    "modelId" text NOT NULL,
    "tier" text NOT NULL,
    "leasedMicroUsd" bigint NOT NULL DEFAULT 0,
    "leasedCalls" bigint NOT NULL DEFAULT 0,
    "leasedTokens" bigint NOT NULL DEFAULT 0,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "assistant_spend_watermark_key_idx" ON "assistant_spend_watermark" USING btree ("day", "providerId", "modelId", "tier");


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
    VALUES ('ilim', '20261219063016354-b5-v2', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219063016354-b5-v2', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
