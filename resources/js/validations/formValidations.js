import * as yup from 'yup';

export const resolver = yup.object({

  role: yup
    .string()
    .oneOf(['admin', 'user', 'bussiness', 'agent'])
    .required('El rol es obligatorio'),

  email: yup
    .string()
    .email('Email no es valido')
    .required('El email es obligatorio'),

  firstName: yup
    .string()
    .max(20, 'Máximo 20 caracteres')
    .required('El nombre es obligatorio'),

  lastName: yup
    .string()
    .max(20, 'Máximo 20 caracteres')
    .required('El apellido es obligatorio'),

  price: yup
    .number()
    .positive()
    .typeError('El precio es obligatorio')
    .required('El precio es obligatorio'),

  address: yup
    .string()
    .max(20, 'Máximo 20 caracteres')
    .required('La direccion es obligatorio'),

  taxNumber: yup
    .number()
    .positive()
    .typeError('El CUIL es obligatorio')
    .required('El CUIL es obligatorio'),

  postalCode: yup
    .number()
    .positive()
    .typeError('El Codigo Postal es obligatorio')
    .required('El Codigo Postal es obligatorio'),
})
