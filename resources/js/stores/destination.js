import { defineStore } from 'pinia';
import { ref, computed } from 'vue';

export const useDestinationStore = defineStore('destination', () => {
    const destinations = ref([
        { id: 1674, state_id: 2, name: 'SAN CLEMENTE DEL TUYU', postal_code: 7105, alfa_zone: 1 },
        { id: 1705, state_id: 2, name: 'VILLA GESELL', postal_code: 7165, alfa_zone: 1 },
        { id: 2755, state_id: 1, name: 'C.A.B.A.', postal_code: 0, alfa_zone: 1 },
        { id: 2778, state_id: 24, name: 'USHUAIA', postal_code: 9410, alfa_zone: 1 },
        { id: 3096, state_id: 8, name: 'MENDOZA', postal_code: 5500, alfa_zone: 1 },
        { id: 4220, state_id: 17, name: 'PUERTO MADRYN', postal_code: 9120, alfa_zone: 1 },
        { id: 4297, state_id: 17, name: 'ESQUEL', postal_code: 9200, alfa_zone: 1 },
        { id: 4313, state_id: 17, name: 'TREVELIN', postal_code: 9203, alfa_zone: 1 },
        { id: 4386, state_id: 17, name: 'EL CALAFATE', postal_code: 9201, alfa_zone: 1 },
        { id: 4691, state_id: 20, name: 'SAN MARTIN DE LOS ANDES', postal_code: 8370, alfa_zone: 1 },
        { id: 4736, state_id: 20, name: 'VILLA LA ANGOSTURA', postal_code: 8407, alfa_zone: 1 },
        { id: 5015, state_id: 23, name: 'EL CHALTEN', postal_code: 9301, alfa_zone: 1 },
        { id: 6173, state_id: 19, name: 'PUERTO IGUAZU', postal_code: 3370, alfa_zone: 1 },
        { id: 8208, state_id: 10, name: 'CAFAYATE', postal_code: 4427, alfa_zone: 1 },
        { id: 8217, state_id: 10, name: 'SALTA', postal_code: 4400, alfa_zone: 1 },
        { id: 8870, state_id: 15, name: 'SAN MIGUEL DE TUCUMAN', postal_code: 4000, alfa_zone: 1 },
        { id: 9738, state_id: 7, name: 'SAN SALVADOR DE JUJUY', postal_code: 4600, alfa_zone: 1 },
        { id: 9964, state_id: 7, name: 'PURMAMARCA', postal_code: 4618, alfa_zone: 1 },
        { id: 10039, state_id: 9, name: 'LA RIOJA', postal_code: 5300, alfa_zone: 1 },
        { id: 11853, state_id: 11, name: 'SAN JUAN', postal_code: 5400, alfa_zone: 1 },
        { id: 12137, state_id: 4, name: 'VILLA GENERAL BELGRANO', postal_code: 5194, alfa_zone: 1 },
        { id: 12260, state_id: 4, name: 'VILLA CARLOS PAZ', postal_code: 5152, alfa_zone: 1 },
        { id: 12440, state_id: 2, name: 'TANDIL', postal_code: 7000, alfa_zone: 1 },
        { id: 12451, state_id: 22, name: 'SAN CARLOS DE BARILOCHE', postal_code: 8400, alfa_zone: 1 },
        { id: 16501, state_id: 2, name: 'MAR DEL PLATA', postal_code: 7600, alfa_zone: 1 },
        { id: 21415, state_id: 4, name: 'CORDOBA', postal_code: 5000, alfa_zone: 1 },
        { id: 3070, state_id: 22, name: 'BALNEARIO LAS GRUTAS', postal_code: 8521, alfa_zone: 1 },
        { id: 1047, state_id: 2, name: 'MIRAMAR', postal_code: 7607, alfa_zone: 1 },
        { id: 12583, state_id: 2, name: 'MERLO', postal_code: 1722, alfa_zone: 1 },
    ]);

    const destinationCount = computed(() => destinations.value.length);

    const getDestinationById = (id) => {
        return destinations.value.find(d => d.id === id) || null;
    };

    return {
        destinations,
        destinationCount,
        getDestinationById,
    };
});
