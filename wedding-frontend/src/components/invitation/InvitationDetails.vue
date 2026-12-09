<script setup>
defineProps({
  groomName: {
    type: String,
    required: true,
  },
  brideName: {
    type: String,
    required: true,
  },
  groomParents: {
    type: String,
    required: true,
  },
  brideParents: {
    type: String,
    required: true,
  },
  groomFamily: {
    type: String,
    required: true,
  },
  brideFamily: {
    type: String,
    required: true,
  },
})
</script>

<template>
  <section class="relative w-full bg-wedding-ivory px-4 pb-10 pt-20 text-center sm:px-8 sm:pt-32">
    <!-- Torn paper effect -->
    <svg
      class="absolute -top-3 left-0 h-4 w-full text-wedding-ivory"
      viewBox="0 0 600 16"
      preserveAspectRatio="none"
      aria-hidden="true"
    >
      <path
        d="M0 10 L48 3 L96 8 L150 2 L204 7 L258 1 L312 6 L366 2 L420 7 L474 2 L528 7 L570 3 L600 8 V16 H0 Z"
        fill="currentColor"
      />
    </svg>

    <!-- Bible verse -->
    <div
      dir="rtl"
      lang="ar"
      class="font-arabic text-xl leading-relaxed text-wedding-text sm:text-2xl"
    >
      <p>{{ $t('invitation.bibleVerse.firstLine') }}</p>

      <p>{{ $t('invitation.bibleVerse.secondLine') }}</p>

      <p class="mt-1 text-lg sm:text-xl">
        {{ $t('invitation.bibleVerse.reference') }}
      </p>
    </div>

    <!-- Together with their families -->
    <p
      class="mt-8 font-body text-[10px] uppercase tracking-[0.25em] text-wedding-text sm:mt-10 sm:text-xs"
    >
      {{ $t('invitation.familyAnnouncement') }}
    </p>

    <!-- Families -->
    <div class="mt-8 flex w-full items-start justify-between gap-4 sm:mt-12">
      <!-- Groom family -->
      <div class="flex min-w-0 flex-1 flex-col items-center gap-2">
        <p class="font-body text-sm text-wedding-text sm:text-lg">
          {{ $t('couple.groom.parents') }}
        </p>

        <p class="font-body text-xs uppercase tracking-[0.25em] text-wedding-gold sm:text-sm">
          {{ $t('couple.groom.familyName') }}
        </p>
      </div>

      <!-- Bride family -->
      <div class="flex min-w-0 flex-1 flex-col items-center gap-2">
        <p class="font-body text-sm text-wedding-text sm:text-lg">
          {{ $t('couple.bride.parents') }}
        </p>

        <p class="font-body text-xs uppercase tracking-[0.25em] text-wedding-gold sm:text-sm">
          {{ $t('couple.bride.familyName') }}
        </p>
      </div>
    </div>

    <!-- Couple names -->
    <h1
      class="mt-8 flex flex-wrap items-center justify-center gap-x-2 font-heading text-[clamp(1.75rem,8vw,3.5rem)] font-semibold italic leading-tight text-wedding-gold sm:mt-10"
    >
      <span>{{ $t('couple.groom.name') }}</span>

      <span class="text-[0.6em] font-normal text-wedding-light-gold">
        {{ $t('invitation.nameSeparator') }}
      </span>

      <span>{{ $t('couple.bride.name') }}</span>
    </h1>

    <!-- Wedding announcement -->
    <p class="mt-6 font-body text-sm leading-relaxed text-wedding-text sm:mt-8 sm:text-lg">
      {{ $t('invitation.announcement') }}
    </p>

    <p class="mt-4 font-heading text-sm uppercase tracking-[0.3em] text-wedding-gold sm:text-base">
      {{ $t('invitation.dateLabel') }}
    </p>
  </section>
</template>
