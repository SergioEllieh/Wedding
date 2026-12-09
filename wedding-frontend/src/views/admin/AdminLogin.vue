
<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'

import Card from 'primevue/card'
import InputText from 'primevue/inputtext'
import Password from 'primevue/password'
import Button from 'primevue/button'
import Message from 'primevue/message'

import { authService } from '@/services/authService'

const router = useRouter()
const { t } = useI18n()

const username = ref('')
const password = ref('')
const loading = ref(false)
const error = ref('')

const login = async () => {
  loading.value = true
  error.value = ''

  try {
    await authService.login({
      username: username.value.trim(),
      password: password.value,
    })

    await router.replace('/admin')
  } catch {
    error.value = t('admin.login.error')
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <main
    class="flex min-h-dvh items-center justify-center
           bg-wedding-background p-4 sm:p-6"
  >
    <Card
      class="w-full max-w-md rounded-2xl!
             border border-brass-light
             bg-wedding-ivory! shadow-lg"
    >
      <template #content>
        <form
          class="flex flex-col gap-5"
          @submit.prevent="login"
        >
          <!-- HEADER -->
          <div class="flex flex-col items-center gap-3 text-center">
            <div
              class="flex size-16 items-center justify-center
                     rounded-full border border-wedding-gold
                     bg-brass-light/20"
            >
              <i class="pi pi-lock text-2xl text-wedding-gold"></i>
            </div>

            <h1 class="font-display text-3xl text-wedding-dark-gold">
              {{ t('admin.login.title') }}
            </h1>

            <p class="font-body text-sm text-wedding-text">
              {{ t('admin.login.description') }}
            </p>
          </div>

          <!-- ERROR -->
          <Message v-if="error" severity="error">
            {{ error }}
          </Message>

          <!-- USERNAME -->
          <div class="flex flex-col gap-2">
            <label for="username" class="text-sm font-medium">
              {{ t('admin.login.username') }}
            </label>

            <InputText
              id="username"
              v-model="username"
              :placeholder="t('admin.login.usernamePlaceholder')"
              autocomplete="username"
              required
              fluid
            />
          </div>

          <!-- PASSWORD -->
          <div class="flex flex-col gap-2">
            <label for="password" class="text-sm font-medium">
              {{ t('admin.login.password') }}
            </label>

            <Password
              input-id="password"
              v-model="password"
              :placeholder="t('admin.login.passwordPlaceholder')"
              :feedback="false"
              autocomplete="current-password"
              toggle-mask
              required
              fluid
            />
          </div>

          <!-- LOGIN BUTTON -->
          <Button
            type="submit"
            icon="pi pi-sign-in"
            :label="t('admin.login.submit')"
            :loading="loading"
            :disabled="!username.trim() || !password"
            class="w-full"
          />

          <p class="text-center text-xs text-wedding-text">
            {{ t('admin.title') }}
          </p>
        </form>
      </template>
    </Card>
  </main>
</template>
