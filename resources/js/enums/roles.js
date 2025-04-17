export const roles = {
  admin: { label: 'Admin', value: 'admin' },
  agency_user: { label: 'Agency User', value: 'agency_user' },
  business_user: { label: 'Business User', value: 'business_user' },
  host_user: { label: 'Host User', value: 'host_user' },
  external_user: { label: 'External User', value: 'external_user' },
  tourist: { label: 'Tourist User', value: 'tourist' },
};

export function getRoleLabel(value) {
  return roles[value]?.label || null;
}