import * as yup from 'yup';
import { roles } from '../enums/roles';

export const resolver = yup.object({

  role: yup
    .string()
    .oneOf(Object.values(roles).map(r => r.value), 'El rol es obligatorio')
    .required('El rol es obligatorio'),

  city: yup
    .string()
    .required('La ciudad de destino es obligatoria')
    .min(2, 'La ciudad de destino es obligatoria'),

  email: yup
    .string()
    .email('Email no es valido')
    .matches(/\.[a-zA-Z]{2,}$/, 'Email no es valido')
    .required('El email es obligatorio'),
  
  startDate: yup
    .date()
    .typeError('La Fecha de Inicio es obligatoria')
    .required('La Fecha de Inicio es obligatoria'),

  finishDate: yup
    .date()
    .typeError('La Fecha de Finalizacion es obligatoria')
    .required('La Fecha de Finalizacion es obligatoria'),

  description: yup
    .string()
    .max(100, 'Máximo 100 caracteres'),

  nameProduct: yup
    .string()
    .max(20, 'Máximo 20 caracteres')
    .required('El nombre de producto es obligatorio'),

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

  priceDiscount: yup
    .number()
    .positive()
    .typeError('El precio de descuento es obligatorio')
    .required('El precio de descuento es obligatorio'),

  address: yup
    .string()
    .max(20, 'Máximo 20 caracteres')
    .required('La direccion es obligatorio'),

  taxNumber: yup
    .string()
    .typeError('El CUIL es obligatorio')
    .max(20, 'Máximo 20 caracteres')
    .required('El CUIL es obligatorio'),

  postalCode: yup
    .number()
    .positive()
    .typeError('El Codigo Postal es obligatorio')
    .required('El Codigo Postal es obligatorio'),

  invoiceNumber: yup
    .string()
    .max(20, 'Máximo 20 caracteres')
    .required('El Numero de Factura es obligatorio'),
})
