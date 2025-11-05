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

  // AlfaModule validation fields
  name: yup
    .string()
    .max(255, 'Máximo 255 caracteres')
    .required('El nombre del módulo es obligatorio'),

  client_price: yup
    .number()
    .min(0, 'El precio debe ser mayor o igual a 0')
    .max(999999.99, 'El precio no puede exceder $999,999.99')
    .typeError('El precio del cliente es obligatorio')
    .required('El precio del cliente es obligatorio'),

  agent_price: yup
    .number()
    .min(0, 'El precio debe ser mayor o igual a 0')
    .max(999999.99, 'El precio no puede exceder $999,999.99')
    .typeError('El precio del agente es obligatorio')
    .required('El precio del agente es obligatorio'),

  first_market_markup: yup
    .number()
    .min(0, 'El markup debe ser mayor o igual a 0')
    .max(100, 'El markup no puede exceder 100%')
    .typeError('El primer markup es obligatorio')
    .required('El primer markup es obligatorio'),

  second_market_markup: yup
    .number()
    .min(0, 'El markup debe ser mayor o igual a 0')
    .max(100, 'El markup no puede exceder 100%')
    .typeError('El segundo markup es obligatorio')
    .required('El segundo markup es obligatorio'),

  minimum_discount_threshold: yup
    .number()
    .min(0, 'El mínimo debe ser mayor o igual a 0')
    .max(999999999.99, 'El mínimo no puede exceder $999,999,999.99')
    .typeError('El mínimo de descuentos es obligatorio')
    .required('El mínimo de descuentos es obligatorio'),

  plan_duration: yup
    .number()
    .integer('La duración debe ser un número entero')
    .min(1, 'La duración debe ser al menos 1 día')
    .max(365, 'La duración no puede exceder 365 días')
    .typeError('La duración del plan es obligatoria')
    .required('La duración del plan es obligatoria'),
})

// External User Invitation Validation Schema
export const externalUserInvitationValidation = yup.object({
  email: yup
    .string()
    .email('Email no es válido')
    .matches(/\.[a-zA-Z]{2,}$/, 'Email no es válido')
    .required('El email es obligatorio'),
  
  alfa_module_id: yup
    .number()
    .typeError('El módulo alfa es obligatorio')
    .required('El módulo alfa es obligatorio'),
})
