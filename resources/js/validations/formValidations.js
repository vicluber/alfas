import * as yup from 'yup';
import { roles } from '../enums/roles';
import { passwordRegex, passwordRequirementsMessage } from './password';

export const resolver = yup.object({

  role: yup
    .string()
    .oneOf(Object.values(roles).map(r => r.value), 'El rol es obligatorio')
    .required('El rol es obligatorio'),

  email: yup
    .string()
    .email('Email no es valido')
    .matches(/\.[a-zA-Z]{2,}$/, 'Email no es valido')
    .required('El email es obligatorio'),
  password: yup
    .string()
    .matches(passwordRegex, passwordRequirementsMessage)
    .required('La contraseña es obligatoria'),

  password_confirmation: yup
    .string()
    .oneOf([yup.ref('password')], 'Las contraseñas no coinciden')
    .required('Debes confirmar la contraseña'),

  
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
    .max(100, 'Máximo 100 caracteres')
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
    .min(0)
    .max(100)
    .typeError('El descuento es obligatorio')
    .required('El descuento es obligatorio'),

  categories: yup
    .array()
    .of(yup.number())
    .optional(),

  address: yup
    .string()
    .max(20, 'Máximo 20 caracteres')
    .required('La direccion es obligatorio'),


  postalCode: yup
    .string()
    .max(20, 'Máximo 20 caracteres')
    .required('El Codigo Postal es obligatorio'),

  country: yup
    .mixed()
    .nullable()
    .transform((value) => value === "" ? null : value)
    .test('is-valid-country', 'Debe seleccionar un país válido', (value) => {
      // Allow null/undefined (not selected)
      if (value === null || value === undefined) return false
      // Allow strings (user typing) - don't show error while typing
      if (typeof value === 'string') return true
      // Require object for final validation (user selected from dropdown)
      return typeof value === 'object' && value !== null
    }),

  state: yup
    .mixed()
    .nullable()
    .transform((value) => value === "" ? null : value)
    .test('is-valid-state', 'Debe seleccionar una provincia válida', (value) => {
      // Allow null/undefined (not selected)
      if (value === null || value === undefined) return false
      // Allow strings (user typing) - don't show error while typing
      if (typeof value === 'string') return true
      // Require object for final validation (user selected from dropdown)
      return typeof value === 'object' && value !== null
    }),

  city: yup
    .mixed()
    .nullable()
    .transform((value) => value === "" ? null : value)
    .test('is-valid-city', 'Debe seleccionar una ciudad válida', (value) => {
      // Allow null/undefined (not selected)
      if (value === null || value === undefined) return false
      // Allow strings (user typing) - don't show error while typing
      if (typeof value === 'string') return true
      // Require object for final validation (user selected from dropdown)
      return typeof value === 'object' && value !== null
    }),

  taxNumber: yup
    .string()
    .max(20, 'Máximo 20 caracteres'),

  invoiceNumber: yup
    .string()
    .max(20, 'Máximo 20 caracteres')
    .required('El Numero de Factura es obligatorio'),

  terms: yup
    .boolean()
    .oneOf([true], 'Debes aceptar los términos y condiciones')
    .required('Debes aceptar los términos y condiciones'),
})
