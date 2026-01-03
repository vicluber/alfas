-- Seed categories by Alfa Module
-- PostgreSQL compatible syntax

WITH modules AS (
  SELECT id, name
  FROM alfa_modules
  WHERE name IN ('Cosmética', 'Turismo', 'Hogar', 'Nutrición')
),
seed_categories AS (
  SELECT *
  FROM (VALUES
    -- Cosmética
    ('Maquillaje', 'maquillaje', 'Productos de maquillaje para rostro y ojos', '#e15d82', 'palette', 'Cosmética'),
    ('Cuidado facial', 'cuidado-facial', 'Limpieza e hidratacion para el rostro', '#e15d82', 'sparkles', 'Cosmética'),
    ('Cuidado capilar', 'cuidado-capilar', 'Shampoo, acondicionador y tratamientos', '#e15d82', 'sun', 'Cosmética'),
    ('Perfumeria', 'perfumeria', 'Fragancias y perfumes', '#e15d82', 'gift', 'Cosmética'),
    ('Manicura y pedicura', 'manicura-pedicura', 'Productos para unas y cuidado de manos', '#e15d82', 'heart', 'Cosmética'),
    ('Dermocosmetica', 'dermocosmetica', 'Cuidado dermatologico especializado', '#e15d82', 'shield', 'Cosmética'),
    ('Accesorios belleza', 'accesorios-belleza', 'Brochas, esponjas y accesorios', '#e15d82', 'star', 'Cosmética'),
    ('Barberia', 'barberia', 'Afeitado y cuidado masculino', '#e15d82', 'user', 'Cosmética'),
    ('Spa y tratamientos', 'spa-tratamientos', 'Mascarillas y tratamientos de spa', '#e15d82', 'leaf', 'Cosmética'),
    ('Depilacion', 'depilacion', 'Ceras y productos de depilacion', '#e15d82', 'scissors', 'Cosmética'),

    -- Turismo
    ('Excursiones', 'excursiones', 'Salidas y excursiones organizadas', '#3291a1', 'map', 'Turismo'),
    ('Alojamiento', 'alojamiento', 'Hoteles, hostels y hospedajes', '#3291a1', 'home', 'Turismo'),
    ('Gastronomia', 'gastronomia', 'Comidas y experiencias gastronomicas', '#3291a1', 'utensils', 'Turismo'),
    ('Transporte turistico', 'transporte-turistico', 'Traslados y transporte para turistas', '#3291a1', 'car', 'Turismo'),
    ('Entradas y pases', 'entradas-pases', 'Tickets para eventos y atracciones', '#3291a1', 'ticket', 'Turismo'),
    ('Experiencias locales', 'experiencias-locales', 'Actividades con guias locales', '#3291a1', 'globe', 'Turismo'),
    ('Tours guiados', 'tours-guiados', 'Recorridos con guia', '#3291a1', 'compass', 'Turismo'),
    ('Aventura', 'aventura', 'Actividades al aire libre y aventura', '#3291a1', 'bolt', 'Turismo'),
    ('Souvenirs', 'souvenirs', 'Recuerdos y regalos para turistas', '#3291a1', 'gift', 'Turismo'),
    ('Alquiler de equipos', 'alquiler-equipos', 'Alquiler de equipos y accesorios', '#3291a1', 'briefcase', 'Turismo'),

    -- Hogar
    ('Almacen', 'almacen', 'Productos de almacen y basicos', '#7a9c59', 'box', 'Hogar'),
    ('Lacteos', 'lacteos', 'Leche, quesos y derivados', '#7a9c59', 'shopping-bag', 'Hogar'),
    ('Bebidas', 'bebidas', 'Bebidas sin alcohol y alcoholicas', '#7a9c59', 'glass', 'Hogar'),
    ('Limpieza del hogar', 'limpieza-hogar', 'Productos de limpieza y desinfeccion', '#7a9c59', 'brush', 'Hogar'),
    ('Higiene personal', 'higiene-personal', 'Cuidado personal y sanitario', '#7a9c59', 'user', 'Hogar'),
    ('Verduleria', 'verduleria', 'Frutas y verduras frescas', '#7a9c59', 'apple', 'Hogar'),
    ('Panaderia', 'panaderia', 'Panificados y pasteleria', '#7a9c59', 'shopping-cart', 'Hogar'),
    ('Carniceria', 'carniceria', 'Carnes y fiambres', '#7a9c59', 'tag', 'Hogar'),
    ('Congelados', 'congelados', 'Productos congelados', '#7a9c59', 'snowflake', 'Hogar'),
    ('Mascotas', 'mascotas', 'Alimentos y cuidado de mascotas', '#7a9c59', 'paw', 'Hogar'),

    -- Nutricion
    ('Suplementos', 'suplementos', 'Suplementos nutricionales', '#f2a541', 'bolt', 'Nutrición'),
    ('Proteinas', 'proteinas', 'Proteinas en polvo y barras', '#f2a541', 'dumbbell', 'Nutrición'),
    ('Vitaminas y minerales', 'vitaminas-minerales', 'Multivitaminicos y minerales', '#f2a541', 'heart', 'Nutrición'),
    ('Snacks saludables', 'snacks-saludables', 'Snacks bajos en azucar y grasas', '#f2a541', 'apple', 'Nutrición'),
    ('Bebidas deportivas', 'bebidas-deportivas', 'Isotonicas y recuperacion', '#f2a541', 'bolt', 'Nutrición'),
    ('Planes alimentarios', 'planes-alimentarios', 'Planes y guias de alimentacion', '#f2a541', 'book', 'Nutrición'),
    ('Sin gluten', 'sin-gluten', 'Productos aptos para celiacos', '#f2a541', 'check', 'Nutrición'),
    ('Vegano', 'vegano', 'Productos de origen vegetal', '#f2a541', 'leaf', 'Nutrición'),
    ('Keto', 'keto', 'Productos para dieta keto', '#f2a541', 'chart-line', 'Nutrición'),
    ('Nutricion deportiva', 'nutricion-deportiva', 'Productos para rendimiento deportivo', '#f2a541', 'trophy', 'Nutrición')
  ) AS seed(name, slug, description, color, icon, module_name)
)
INSERT INTO categories (name, slug, description, color, icon, is_active, alfa_module_id, created_at, updated_at)
SELECT
  seed.name,
  seed.slug,
  seed.description,
  seed.color,
  seed.icon,
  true,
  modules.id,
  NOW(),
  NOW()
FROM seed_categories seed
JOIN modules ON modules.name = seed.module_name
ON CONFLICT DO NOTHING;
