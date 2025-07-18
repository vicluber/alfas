export const businessRoles = {
  service: { label: 'Servicio', value: 'service' },
  retail: { label: 'Retail', value: 'retail' },
  restaurant: { label: 'Restaurante', value: 'restaurant' },
  host: { label: 'Host', value: 'host' },
};

export function getBusinessRoleLabel(value) {
  return businessRoles[value]?.label || null;
}
