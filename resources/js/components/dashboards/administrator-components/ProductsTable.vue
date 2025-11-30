<template>
  <Table
    tableName="Businesses"
    :apiGetRequest="api.getBusinesses"
    :nodeFormatter="formatBusinessNodes"
  />
</template>

<script setup>
  import Table from '../../common/Table.vue';
  import api from '../../../services/api';

const formatBusinessNodes = (businesses) => {
  return businesses.map((business, index) => ({
    key: index.toString(),
    data: {
      name: business.name,
      size: 'S/D',
      type: 'Business',
    },
    children: business.products.map((product, pIndex) => ({
      key: `${index}-${pIndex}`,
      data: {
        name: product.name,
        size: `<span class="text-decoration-line-through me-1">${product.price} USD</span> <span>${(product.price - product.price * product.discount / 100).toFixed(2)} USD</span>`,
        type: `Product${product.categories && product.categories.length > 0 ? ` (${product.categories.map(cat => cat.name).join(', ')})` : ''}`,
      }
    }))
  }));
};
</script>
