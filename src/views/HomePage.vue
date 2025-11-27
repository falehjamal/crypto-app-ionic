<template>
  <ion-page>
    <ion-header>
      <ion-toolbar>
        <ion-title>Crypto Tracker UT</ion-title>
      </ion-toolbar>
    </ion-header>
    <ion-content :fullscreen="true">
      <div class="top-action">
        <ion-button expand="block" color="primary" @click="refreshData" :disabled="loading">
          {{ loading ? 'Memuat...' : 'Refresh' }}
        </ion-button>
        <p v-if="errorMessage" class="error-text">{{ errorMessage }}</p>
      </div>
      <ion-list>
        <ion-item v-for="coin in coins" :key="coin.id" lines="full">
          <ion-label>
            <div class="coin-rank">Rank #{{ coin.rank }}</div>
            <div class="coin-name">
              {{ coin.name }}
              <span class="coin-symbol">({{ coin.symbol }})</span>
            </div>
            <div class="coin-price">{{ formatPrice(coin.price_usd) }}</div>
          </ion-label>
        </ion-item>
        <ion-item v-if="!coins.length && !loading" lines="none">
          <ion-label>Data crypto belum tersedia.</ion-label>
        </ion-item>
      </ion-list>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue';
import {
  IonButton,
  IonContent,
  IonHeader,
  IonItem,
  IonLabel,
  IonList,
  IonPage,
  IonTitle,
  IonToolbar
} from '@ionic/vue';

const API_URL = 'https://api.coinlore.net/api/tickers/';

type CoinTicker = {
  id: string;
  rank: string;
  name: string;
  symbol: string;
  price_usd: string;
};

const coins = ref<CoinTicker[]>([]);
const loading = ref(false);
const errorMessage = ref('');

const fetchCoins = async () => {
  loading.value = true;
  errorMessage.value = '';
  try {
    const response = await fetch(API_URL);
    if (!response.ok) {
      throw new Error('Gagal memuat data dari server');
    }
    const payload = await response.json();
    coins.value = payload?.data ?? [];
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Terjadi kesalahan tak terduga';
    errorMessage.value = message;
  } finally {
    loading.value = false;
  }
};

const refreshData = () => {
  if (!loading.value) {
    fetchCoins();
  }
};

const formatPrice = (value: string) => {
  const price = Number(value);
  if (Number.isNaN(price)) {
    return '$0.00';
  }
  return price.toLocaleString('en-US', {
    style: 'currency',
    currency: 'USD',
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  });
};

onMounted(fetchCoins);
</script>

<style scoped>
.top-action {
  padding: 16px;
  margin-top: 10px;
}

.error-text {
  margin-top: 8px;
  color: #f05a67;
  font-size: 14px;
}

.coin-rank {
  font-size: 14px;
  color: #64748b;
  margin-bottom: 4px;
}

.coin-name {
  font-size: 18px;
  font-weight: 600;
}

.coin-symbol {
  font-size: 14px;
  color: #94a3b8;
  margin-left: 4px;
}

.coin-price {
  margin-top: 6px;
  font-size: 16px;
  font-weight: 600;
  color: #0f9668;
}
</style>
