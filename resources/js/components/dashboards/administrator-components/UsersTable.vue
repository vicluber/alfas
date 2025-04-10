<template>
    <Table
      tableName="Users"
      :apiGetRequest="api.getUsers"
      :nodeFormatter="formatUsersNodes"
    />
  </template>
  
  <script setup>
  import Table from '../../common/Table.vue';
  import api from '../../../services/api';
  
  const formatUsersNodes = (users) => {
    return users.map((user, index) => ({
      key: index.toString(),
      data: {
        name: user.username,
        size: 'N/A',
        type: 'User',
      },
      children: users.products.map((product, pIndex) => ({
        key: `${index}-${pIndex}`,
        data: {
          name: product.name,
          size: `${product.price} USD`,
          type: 'Product',
        }
      }))
    }));
  };
  </script>
  