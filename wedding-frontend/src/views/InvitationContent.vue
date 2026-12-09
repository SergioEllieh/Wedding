<script setup>
import { ref, provide } from 'vue'

import InvitationLayout from '@/layouts/InvitationLayout.vue'

import OpeningScreen from '@/components/invitation/OpeningScreen.vue'
import HeroSection from '@/components/invitation/HeroSection.vue'
import InvitationDetails from '@/components/invitation/InvitationDetails.vue'
import ScratchDate from '@/components/invitation/ScratchDate.vue'
import Countdown from '@/components/invitation/Count-Down.vue'
import OurStory from '@/components/invitation/OurStory.vue'
import WeddingLocations from '@/components/invitation/WeddingLocations.vue'
import WeddingGift from '@/components/invitation/WeddingGift.vue'
import RSVPSection from '@/components/invitation/rsvp/RSVPSection.vue'
import InvitationFooter from '@/components/invitation/InvitationFooter.vue'

//import LanguageSwitcher from '@/components/common/LanguageSwitcher.vue'
import MusicPlayer from '@/components/common/MusicPlayer.vue'
import PhotoSeparator from '@/components/common/PhotoSeparator.vue'

import { useMusic } from '@/composables/useMusic'
import { getImage, getAudio } from '@/utils/mediaHelper'

import { weddingService } from '@/services/weddingService'

const { wedding, media } = defineProps({
  wedding: { type: Object, required: true },
  media: { type: Object, required: true },
})
const visible = wedding.visibility ?? {}
const imageFor = (slot, filename) => (
  !Object.hasOwn(media, slot) || media[slot] === 'bundled'
    ? getImage(filename)
    : media[slot] ? weddingService.mediaUrl(media[slot]) : undefined
)
provide('invitationSettings', wedding)
provide('invitationImage', imageFor)

// Invitation state
const isOpened = ref(false)
const isDateRevealed = ref(false)
const invitationDetails = ref(null)

// Wedding media
const images = wedding.images
const separators = images.separators
const music = { ...wedding.music, enabled: media.music !== null && wedding.music.enabled }

// Music player
const { isPlaying, play, toggleMusic } = useMusic(
  media.music ? weddingService.mediaUrl(media.music.path) : getAudio(music.file),
  music,
)

// Open invitation
const openInvitation = () => {
  isOpened.value = true

  if (music.enabled && music.playOnOpen) {
    play()
  }
}

// Scroll to invitation details
const scrollToDetails = () => {
  if (invitationDetails.value) {
    invitationDetails.value.scrollIntoView({
      behavior: 'smooth',
    })
  }
}

// Unlock invitation sections
const handleDateRevealed = () => {
  isDateRevealed.value = true
}
</script>

<template>
  <InvitationLayout>
    <!-- Floating controls -->
    <div dir="ltr" class="fixed top-4 right-4 z-50 flex items-center gap-3 sm:top-6 sm:right-6">
      <MusicPlayer v-if="isOpened && music.enabled" :is-playing="isPlaying" @toggle="toggleMusic" />

      <!--<LanguageSwitcher />-->
    </div>

    <!-- Wedding invitation content -->
    <div v-if="isOpened">
      <!-- Hero section -->
      <HeroSection :image="imageFor('hero', images.hero)" @scroll="scrollToDetails" />

      <!-- Invitation details -->
      <div ref="invitationDetails">
        <InvitationDetails v-if="visible.invitation !== false" :show-verse="visible.verse !== false && wedding.verse.enabled" />

        <ScratchDate v-if="visible.date !== false" :date="wedding.weddingDate.date" @completed="handleDateRevealed" />
      </div>

      <!-- Sections unlocked after scratching -->
      <template v-if="isDateRevealed || visible.date === false">
        <!-- Countdown -->
        <PhotoSeparator
          v-if="visible.countdown !== false"
          :image="imageFor('separator.countdown', separators.countdown.image)"
          :position="separators.countdown.position"
        />

        <Countdown v-if="visible.countdown !== false" :wedding-date="wedding.weddingDate.dateTime" />

        <!-- Our story -->
        <PhotoSeparator
          v-if="visible.story !== false"
          :image="imageFor('separator.story', separators.story.image)"
          :position="separators.story.position"
        />

        <OurStory v-if="visible.story !== false" />

        <!-- Wedding locations -->
        <PhotoSeparator
          v-if="visible.location !== false"
          :image="imageFor('separator.locations', separators.locations.image)"
          :position="separators.locations.position"
        />

        <WeddingLocations v-if="visible.location !== false" />

        <!-- Wedding gift -->
        <template v-if="wedding.gift.enabled">
          <PhotoSeparator
            :image="imageFor('separator.gift', separators.gift.image)"
            :position="separators.gift.position"
          />

          <WeddingGift />
        </template>

        <!-- RSVP -->
        <template v-if="wedding.rsvp.enabled">
          <PhotoSeparator
            :image="imageFor('separator.rsvp', separators.rsvp.image)"
            :position="separators.rsvp.position"
          />

          <RSVPSection />
        </template>

        <!-- Footer -->
        <PhotoSeparator
          v-if="visible.footer !== false"
          :image="imageFor('separator.footer', separators.footer.image)"
          :position="separators.footer.position"
        />

        <InvitationFooter v-if="visible.footer !== false" />
      </template>
    </div>

    <!-- Opening screen -->
    <Transition
      leave-active-class="transition-opacity duration-1000 ease-in-out motion-reduce:duration-0"
      leave-from-class="opacity-100"
      leave-to-class="opacity-0"
    >
      <div v-if="!isOpened" class="fixed inset-0 z-50 mx-auto w-full max-w-invitation">
        <OpeningScreen :image="imageFor('opening', images.opening)" @open="openInvitation" />
      </div>
    </Transition>
  </InvitationLayout>
</template>
