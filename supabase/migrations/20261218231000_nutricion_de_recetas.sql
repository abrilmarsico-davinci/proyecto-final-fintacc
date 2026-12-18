-- Fintacc · claves de la información nutricional de las recetas
-- Las claves de nutrition van en inglés, como las columnas: "calories", "proteins", "carbohydrates" y "fats".
-- Las recetas cargadas con la clave "grasas" pasan a "fats".
-- Se puede volver a correr sin romper datos existentes.

update public.recipes
set nutrition = (nutrition - 'grasas') || jsonb_build_object('fats', nutrition -> 'grasas')
where nutrition ? 'grasas';
