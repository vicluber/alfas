<template>
  <Table
    tableName="People"
    :apiGetRequest="apiGetRequest"
    :nodeFormatter="formatPersonNodes"
  />
</template>

<script setup>
import Table from '../Table.vue';
import api from '../../services/api';

const apiGetRequest = api.getPeople;

const formatPersonNodes = (people) => {
  return people.map((person, index) => ({
    key: index.toString(),
    data: {
      name: person.first_name,
      size: person.tax_number,
      type: 'person',
    },
    children: []
  }));
};
</script>
