# Frontend Form Validation Guide

## Overview

The Alfas frontend uses **local validation schemas** for all forms. Each form defines its own validation rules using **Yup**, ensuring clean, maintainable, and conflict-free validation.

---

## Architecture

### ✅ Current Approach (Local Validation)

Each form file contains:
1. **Yup import** - `import * as yup from 'yup'`
2. **Local validation schema** - Defines rules only for fields in that form
3. **BaseForm integration** - Passes schema via `:validation-schema` prop

```vue
<script setup>
import * as yup from 'yup'
import BaseForm from '@/js/components/common/BaseForm.vue'

// Local validation schema - ONLY fields in THIS form
const validationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  password: yup.string().min(8, 'Mínimo 8 caracteres').required('La contraseña es obligatoria'),
  terms: yup.boolean().oneOf([true], 'Debes aceptar los términos').required()
})
</script>

<template>
  <BaseForm
    @submit="onSubmit"
    :validation-schema="validationSchema"
    :initial-values="{ email: '', password: '', terms: false }"
  >
    <EmailField name="email" />
    <PasswordField name="password" />
    <CheckboxField name="terms" />
  </BaseForm>
</template>
```

### ❌ Old Approach (DEPRECATED - DO NOT USE)

~~A global `formValidations.js` file with all validation rules~~ - **REMOVED**

---

## BaseForm Component

### Props

| Prop | Type | Required | Default | Description |
|------|------|----------|---------|-------------|
| `validationSchema` | Object | ✅ Yes | - | Yup validation schema |
| `initialValues` | Object | No | `{}` | Initial form values |
| `resetOnSubmit` | Boolean | No | `true` | Reset form after submit |
| `validateOnSubmit` | Boolean | No | `true` | When to validate |
| `showSubmit` | Boolean | No | `true` | Show submit button |
| `className` | String | No | `''` | CSS class |
| `autocomplete` | String | No | `'off'` | Autocomplete attribute |

### Example Usage

```vue
<BaseForm
  @submit="handleSubmit"
  :validation-schema="validationSchema"
  :initial-values="{ email: userEmail, terms: false }"
  :reset-on-submit="false"
  class="my-form"
>
  <!-- Form fields here -->
</BaseForm>
```

---

## Yup Validation Rules

### Common Field Types

#### 1. **Text Fields**
```javascript
firstName: yup.string()
  .max(20, 'Máximo 20 caracteres')
  .required('El nombre es obligatorio')
```

#### 2. **Email Fields**
```javascript
email: yup.string()
  .email('Email no es válido')
  .matches(/\.[a-zA-Z]{2,}$/, 'Email no es válido')
  .required('El email es obligatorio')
```

#### 3. **Password Fields**
```javascript
const passwordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$/
const passwordMessage = 'La contraseña debe tener al menos 8 caracteres e incluir mayúsculas, minúsculas, números y símbolos.'

password: yup.string()
  .matches(passwordRegex, passwordMessage)
  .required('La contraseña es obligatoria'),

password_confirmation: yup.string()
  .oneOf([yup.ref('password')], 'Las contraseñas no coinciden')
  .required('Debes confirmar la contraseña')
```

#### 4. **Number Fields**
```javascript
price: yup.number()
  .positive('Debe ser un número positivo')
  .typeError('El precio es obligatorio')
  .required('El precio es obligatorio')
```

#### 5. **Percentage Fields**
```javascript
discount: yup.number()
  .min(0, 'Mínimo 0')
  .max(100, 'Máximo 100')
  .typeError('El descuento es obligatorio')
  .required('El descuento es obligatorio')
```

#### 6. **Date Fields**
```javascript
startDate: yup.date()
  .typeError('La Fecha de Inicio es obligatoria')
  .required('La Fecha de Inicio es obligatoria'),

finishDate: yup.date()
  .typeError('La Fecha de Finalización es obligatoria')
  .required('La Fecha de Finalización es obligatoria')
  .min(yup.ref('startDate'), 'Debe ser posterior a la fecha de inicio')
```

#### 7. **Select/Dropdown Fields**
```javascript
state: yup.mixed()
  .required('Debe seleccionar una provincia')
  .test('is-valid', 'Debe seleccionar una provincia válida', (value) => {
    if (value === null || value === undefined) return false
    if (typeof value === 'string') return true  // Allow typing
    return typeof value === 'object' && value !== null  // Require object for selection
  })
```

#### 8. **Checkbox Fields (Terms & Conditions)**
```javascript
terms: yup.boolean()
  .oneOf([true], 'Debes aceptar los términos y condiciones')
  .required('Debes aceptar los términos')
```

#### 9. **Array Fields**
```javascript
categories: yup.array()
  .of(yup.number())
  .optional()
```

#### 10. **Optional Fields**
```javascript
description: yup.string()
  .max(100, 'Máximo 100 caracteres')  // No .required()
```

---

## Complete Examples

### Example 1: User Registration Form

```vue
<script setup>
import { ref } from 'vue'
import * as yup from 'yup'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { EmailField, PasswordConfirmationField, TextField, CheckboxField } from '@/js/components/common/form-fields'
import api from '@/js/services/api'

// Password validation
const passwordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$/
const passwordMessage = 'La contraseña debe tener al menos 8 caracteres e incluir mayúsculas, minúsculas, números y símbolos.'

// Validation schema
const validationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio'),
  password: yup.string().matches(passwordRegex, passwordMessage).required('La contraseña es obligatoria'),
  password_confirmation: yup.string().oneOf([yup.ref('password')], 'Las contraseñas no coinciden').required('Debes confirmar la contraseña'),
  firstName: yup.string().max(20, 'Máximo 20 caracteres').required('El nombre es obligatorio'),
  lastName: yup.string().max(20, 'Máximo 20 caracteres').required('El apellido es obligatorio'),
  terms: yup.boolean().oneOf([true], 'Debes aceptar los términos y condiciones').required('Debes aceptar los términos'),
})

const onSubmit = async (formValues) => {
  try {
    await api.register({
      email: formValues.email,
      password: formValues.password,
      password_confirmation: formValues.password_confirmation,
      first_name: formValues.firstName,
      last_name: formValues.lastName,
      terms: formValues.terms ? 1 : 0  // Convert boolean to 1/0 for Laravel
    })
  } catch (error) {
    console.error('Registration failed:', error)
  }
}
</script>

<template>
  <BaseForm
    @submit="onSubmit"
    :validation-schema="validationSchema"
    :initial-values="{ terms: false }"
  >
    <EmailField name="email" label="Email" />
    <PasswordConfirmationField />
    <TextField name="firstName" label="Nombre" />
    <TextField name="lastName" label="Apellido" />
    <CheckboxField name="terms">
      Acepto los términos y condiciones
    </CheckboxField>
    <button type="submit">Registrarse</button>
  </BaseForm>
</template>
```

### Example 2: Product Creation Form

```vue
<script setup>
import * as yup from 'yup'
import BaseForm from '@/js/components/common/BaseForm.vue'
import { TextField, NumberField, PercentageField, DescriptionField } from '@/js/components/common/form-fields'
import api from '@/js/services/api'

// Validation schema
const validationSchema = yup.object({
  nameProduct: yup.string().max(100, 'Máximo 100 caracteres').required('El nombre de producto es obligatorio'),
  description: yup.string().max(100, 'Máximo 100 caracteres'),  // Optional
  price: yup.number().positive().typeError('El precio es obligatorio').required('El precio es obligatorio'),
  priceDiscount: yup.number().min(0).max(100).typeError('El descuento es obligatorio').required('El descuento es obligatorio'),
})

const onSubmit = async (formValues) => {
  await api.createProduct({
    name: formValues.nameProduct,
    description: formValues.description,
    price: formValues.price,
    discount: formValues.priceDiscount
  })
}
</script>

<template>
  <BaseForm @submit="onSubmit" :validation-schema="validationSchema">
    <TextField name="nameProduct" label="Nombre del Producto" />
    <DescriptionField name="description" label="Descripción" />
    <NumberField name="price" label="Precio" />
    <PercentageField name="priceDiscount" label="Descuento %" />
    <button type="submit">Crear Producto</button>
  </BaseForm>
</template>
```

### Example 3: Minimal Validation (Display-Only Forms)

For forms that only display data (no validation needed):

```vue
<script setup>
import * as yup from 'yup'
import BaseForm from '@/js/components/common/BaseForm.vue'

// Minimal validation - display-only form
const validationSchema = yup.object({})
</script>

<template>
  <BaseForm
    :validation-schema="validationSchema"
    :initialValues="data"
    :showSubmit="false"
  >
    <TextField name="id" label="ID" :disabled="true" />
    <TextField name="status" label="Estado" :disabled="true" />
  </BaseForm>
</template>
```

---

## Special Cases

### 1. **Checkbox for Terms & Conditions**

**IMPORTANT:** Always initialize checkbox fields to `false` in `initial-values`:

```vue
<BaseForm
  :validation-schema="validationSchema"
  :initial-values="{ terms: false }"  <!-- Critical! -->
>
  <CheckboxField name="terms">
    Acepto los términos y condiciones
  </CheckboxField>
</BaseForm>
```

**Backend Integration:**
Laravel's `accepted` validation rule expects `1`, not `true`:

```javascript
const onSubmit = async (formValues) => {
  await api.submit({
    ...formValues,
    terms: formValues.terms ? 1 : 0  // Convert boolean to integer
  })
}
```

### 2. **Location Fields (State, City, Neighborhood)**

Location dropdowns return objects, validate as `mixed`:

```javascript
state: yup.mixed()
  .required('Debe seleccionar una provincia')
  .test('is-valid-state', 'Debe seleccionar una provincia válida', (value) => {
    if (value === null || value === undefined) return false
    if (typeof value === 'string') return true  // Allow typing in autocomplete
    return typeof value === 'object' && value !== null  // Selected from dropdown
  }),

city: yup.mixed()
  .required('Debe seleccionar una ciudad')
  .test('is-valid-city', 'Debe seleccionar una ciudad válida', (value) => {
    if (value === null || value === undefined) return false
    if (typeof value === 'string') return true
    return typeof value === 'object' && value !== null
  })
```

**API Call:**
Extract the `id` from the object:

```javascript
const onSubmit = async (formValues) => {
  await api.submit({
    city_id: formValues.city?.id,
    state_id: formValues.state?.id,
    neighborhood_id: formValues.neighborhood?.id
  })
}
```

### 3. **Password Confirmation**

Always use `yup.ref()` to match passwords:

```javascript
password: yup.string()
  .matches(passwordRegex, passwordMessage)
  .required('La contraseña es obligatoria'),

password_confirmation: yup.string()
  .oneOf([yup.ref('password')], 'Las contraseñas no coinciden')  // Reference 'password' field
  .required('Debes confirmar la contraseña')
```

---

## Common Patterns

### Pattern 1: Reusable Password Validation

Create constants for reusable validation:

```javascript
// At the top of your component
const passwordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$/
const passwordMessage = 'La contraseña debe tener al menos 8 caracteres e incluir mayúsculas, minúsculas, números y símbolos.'

const validationSchema = yup.object({
  password: yup.string().matches(passwordRegex, passwordMessage).required('La contraseña es obligatoria'),
  password_confirmation: yup.string().oneOf([yup.ref('password')], 'Las contraseñas no coinciden').required('Debes confirmar la contraseña')
})
```

### Pattern 2: Optional Fields with Max Length

```javascript
description: yup.string().max(100, 'Máximo 100 caracteres')  // No .required()
```

### Pattern 3: Conditional Validation

```javascript
const validationSchema = yup.object().shape({
  role: yup.string().required('El rol es obligatorio'),
  agencyId: yup.number().when('role', {
    is: 'agency_user',
    then: (schema) => schema.required('El ID de agencia es obligatorio'),
    otherwise: (schema) => schema.optional()
  })
})
```

---

## Best Practices

### ✅ DO

1. **Create local validation schemas** in each form file
2. **Only validate fields that exist** in that form
3. **Use Spanish error messages** for consistency
4. **Initialize checkbox fields to `false`**
5. **Convert boolean checkboxes to `1/0`** for Laravel backend
6. **Extract object IDs** for dropdown fields (`.city?.id`)
7. **Use `yup.ref()`** for password confirmation
8. **Keep schemas simple** - only validate what's necessary

### ❌ DON'T

1. **Don't create global validation files**
2. **Don't validate fields that don't exist in the form**
3. **Don't forget to pass `:validation-schema` to BaseForm**
4. **Don't forget to initialize terms checkboxes**
5. **Don't send boolean `true` to Laravel's `accepted` rule** - use `1`
6. **Don't reuse validation schemas across different forms**

---

## Troubleshooting

### Problem: "The terms field must be accepted"

**Cause:** Terms checkbox not initialized or not sent to backend

**Solution:**
```vue
<!-- 1. Initialize in form -->
<BaseForm :initial-values="{ terms: false }">
  <CheckboxField name="terms" />
</BaseForm>

<!-- 2. Send to backend as 1/0 -->
<script>
const onSubmit = async (formValues) => {
  await api.submit({
    terms: formValues.terms ? 1 : 0
  })
}
</script>
```

### Problem: Checkbox shows checkmark but validation fails

**Cause:** Form state not updating when checkbox is clicked

**Solution:** Make sure `validationSchema` is defined and passed to BaseForm

### Problem: "Field X is required" but field doesn't exist in form

**Cause:** Using wrong validation schema or missing field in schema

**Solution:** Ensure validation schema only includes fields that exist in the form

### Problem: Dropdown validation always fails

**Cause:** Validating dropdown as string instead of object

**Solution:** Use `yup.mixed()` with custom test:
```javascript
city: yup.mixed()
  .test('is-valid', 'Invalid selection', (value) => {
    return typeof value === 'object' && value !== null
  })
```

---

## Migration Guide (Legacy Code)

If you find old code using global validation:

### Before (Old - WRONG)
```vue
<script setup>
import BaseForm from '@/js/components/common/BaseForm.vue'
// No validation schema defined
</script>

<template>
  <BaseForm @submit="onSubmit">  <!-- Missing :validation-schema -->
    <EmailField name="email" />
  </BaseForm>
</template>
```

### After (New - CORRECT)
```vue
<script setup>
import * as yup from 'yup'
import BaseForm from '@/js/components/common/BaseForm.vue'

const validationSchema = yup.object({
  email: yup.string().email('Email no es válido').required('El email es obligatorio')
})
</script>

<template>
  <BaseForm @submit="onSubmit" :validation-schema="validationSchema">
    <EmailField name="email" />
  </BaseForm>
</template>
```

---

## Related Documentation

- [PrimeVue Forms Documentation](https://primevue.org/forms/)
- [Yup Validation Documentation](https://github.com/jquense/yup)
- `CLAUDE.md` - Custom form fields (TextField, CheckboxField, etc.)

---

## Summary

✅ **Every form has its own validation schema**
✅ **Schemas only validate fields in that form**
✅ **Use Yup for all validation rules**
✅ **Pass schema to BaseForm via `:validation-schema` prop**
✅ **Initialize checkboxes to `false`, send as `1/0` to backend**

**Result:** Clean, maintainable, conflict-free validation! 🎉
