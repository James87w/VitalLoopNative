/*This is the new schema for the VitalLoop database*/
-- All name are in English, multi-language support is not implemented yet, only name_zh is partially finished

-- audit_logs
-- thie table is not in use yet, for future use only
CREATE TABLE public.audit_logs (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  actor_id uuid,
  action text,
  target_id uuid,
  details jsonb,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT audit_logs_pkey PRIMARY KEY (id)
);

-- body_metrics
-- this table is used to store the body metrics of the user
CREATE TABLE public.body_metrics (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL,
  date date NOT NULL DEFAULT CURRENT_DATE,
  weight_kg numeric,
  body_fat_pct numeric,
  skeletal_muscle_kg numeric,
  source text DEFAULT 'manual'::text,
  created_at timestamp with time zone DEFAULT now(),
  deleted_at timestamp with time zone,
  CONSTRAINT body_metrics_pkey PRIMARY KEY (id),
  CONSTRAINT body_metrics_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id)
);

-- body_regions
-- this table is used to store the body regions of the user
-- body regions are the parts of the body that are used in the exercises
CREATE TABLE public.body_regions (
  id integer NOT NULL DEFAULT nextval('body_regions_id_seq'::regclass),
  name text NOT NULL UNIQUE,
  name_zh text,
  CONSTRAINT body_regions_pkey PRIMARY KEY (id)
);

-- comments
-- this table is not in use yet, for future use only
-- this table is used to store the comments of the user
-- comments are the comments of the user on the posts
CREATE TABLE public.comments (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL,
  post_id uuid NOT NULL,
  parent_id uuid,
  content text NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  deleted_at timestamp with time zone,
  CONSTRAINT comments_pkey PRIMARY KEY (id),
  CONSTRAINT comments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id),
  CONSTRAINT comments_post_id_fkey FOREIGN KEY (post_id) REFERENCES public.posts(id),
  CONSTRAINT comments_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.comments(id)
);

-- daily_summaries
-- this table is used to store the daily summaries of the user
CREATE TABLE public.daily_summaries (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL,
  date date NOT NULL,
  total_calories_in integer,
  total_calories_burned integer,
  macros_total jsonb,
  steps_count integer,
  sleep_minutes integer,
  CONSTRAINT daily_summaries_pkey PRIMARY KEY (id),
  CONSTRAINT daily_summaries_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id)
);

-- equipment
-- this table is used to store the equipment for workout
-- equipment are the tools that are used in the exercises
CREATE TABLE public.equipment (
  id integer NOT NULL DEFAULT nextval('equipment_id_seq'::regclass),
  name text NOT NULL UNIQUE,
  icon_url text,
  created_at timestamp with time zone DEFAULT now(),
  name_zh text,
  CONSTRAINT equipment_pkey PRIMARY KEY (id)
);

-- exercise_categories
-- this table is used to store the exercise categories
-- exercise categories are the categories of the exercises
CREATE TABLE public.exercise_categories (
  id integer NOT NULL DEFAULT nextval('exercise_categories_id_seq'::regclass),
  name text NOT NULL UNIQUE,
  description text,
  default_tracker_mode text DEFAULT 'strength'::text,
  name_zh text,
  CONSTRAINT exercise_categories_pkey PRIMARY KEY (id)
);

-- exercise_library
-- this table is used to store the exercise library
-- exercise library are the exercises that are available in the app
-- exercise library only store system exercises right now, user will have ability to add custom exercises in this table
CREATE TABLE public.exercise_library (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  created_by uuid,
  name text NOT NULL,
  category_id integer,
  video_url text,
  metadata jsonb,
  created_at timestamp with time zone DEFAULT now(),
  deleted_at timestamp with time zone,
  parent_exercise_id uuid,
  settings jsonb DEFAULT '{}'::jsonb, -- this is for web/react project only, SwiftData will not use this field
  transfer_factor numeric DEFAULT 1.0,
  target_muscle_ids ARRAY DEFAULT '{}'::integer[],
  synergist_muscle_ids ARRAY DEFAULT '{}'::integer[],
  stabilizer_muscle_ids ARRAY DEFAULT '{}'::integer[],
  dynamic_stabilizer_muscle_ids ARRAY DEFAULT '{}'::integer[],
  antagonist_stabilizer_muscle_ids ARRAY DEFAULT '{}'::integer[],
  equipment_ids ARRAY DEFAULT '{}'::integer[],
  description text,
  name_zh text,
  parameter_ids ARRAY DEFAULT '{}'::integer[],
  CONSTRAINT exercise_library_pkey PRIMARY KEY (id),
  CONSTRAINT exercise_library_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.profiles(id),
  CONSTRAINT exercise_library_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.exercise_categories(id),
  CONSTRAINT exercise_library_parent_exercise_id_fkey FOREIGN KEY (parent_exercise_id) REFERENCES public.exercise_library(id)
);

-- follows
-- this table is not in use yet, for future use only
-- this table is used to store the follows of the user
-- follows are the follows of the user on the user
CREATE TABLE public.follows (
  follower_id uuid NOT NULL,
  following_id uuid NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT follows_pkey PRIMARY KEY (follower_id, following_id),
  CONSTRAINT follows_follower_id_fkey FOREIGN KEY (follower_id) REFERENCES public.profiles(id),
  CONSTRAINT follows_following_id_fkey FOREIGN KEY (following_id) REFERENCES public.profiles(id)
);

-- moderation_queue
-- this table is not in use yet, for future use only
-- this table is used to store the moderation queue of the user
-- moderation queue are the moderation queue of the user on the user
CREATE TABLE public.moderation_queue (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  target_id uuid,
  target_type text,
  status text DEFAULT 'pending'::text,
  admin_notes text,
  evidence_snapshot jsonb,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT moderation_queue_pkey PRIMARY KEY (id)
);

-- muscle_groups
-- this table is used to store the muscle groups of the user
-- muscle groups are the muscle groups of the user
CREATE TABLE public.muscle_groups (
  id integer NOT NULL DEFAULT nextval('muscle_groups_id_seq'::regclass),
  name text NOT NULL UNIQUE,
  region_id integer,
  name_zh text,
  CONSTRAINT muscle_groups_pkey PRIMARY KEY (id),
  CONSTRAINT fk_muscle_groups_region FOREIGN KEY (region_id) REFERENCES public.body_regions(id)
);

-- posts
-- this table is not in use yet, for future use only
-- this table is used to store the posts of the user
-- posts are the posts of the user on the app
CREATE TABLE public.posts (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL,
  content text,
  image_urls ARRAY,
  linked_session_id uuid,
  visibility text DEFAULT 'public'::text,
  created_at timestamp with time zone DEFAULT now(),
  deleted_at timestamp with time zone,
  CONSTRAINT posts_pkey PRIMARY KEY (id),
  CONSTRAINT posts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id),
  CONSTRAINT posts_linked_session_id_fkey FOREIGN KEY (linked_session_id) REFERENCES public.workout_sessions(id)
);

-- profiles
-- this table is used to store the profiles of the user
-- profiles are the profiles of the user on the app
CREATE TABLE public.profiles (
  id uuid NOT NULL,
  username text UNIQUE,
  full_name text,
  avatar_url text,
  roles ARRAY DEFAULT ARRAY['user'::text],
  verification_status text DEFAULT 'none'::text CHECK (verification_status = ANY (ARRAY['none'::text, 'pending'::text, 'approved'::text, 'rejected'::text])),
  gender text CHECK (gender = ANY (ARRAY['male'::text, 'female'::text, 'other'::text])),
  birthday date,
  height_cm numeric,
  country_code text,
  theme_preference jsonb DEFAULT '{"mode": "system"}'::jsonb,
  unit_preference text DEFAULT 'metric'::text,
  social_links jsonb,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  deleted_at timestamp with time zone,
  email text,
  CONSTRAINT profiles_pkey PRIMARY KEY (id),
  CONSTRAINT profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id)
);

-- service_relationships
-- this table is not in use yet, for future use only
-- this table is used to store the service relationships of the user
-- service relationships are the service relationships of the user on the app
CREATE TABLE public.service_relationships (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  client_id uuid NOT NULL,
  provider_id uuid NOT NULL,
  status text CHECK (status = ANY (ARRAY['active'::text, 'pending'::text, 'expired'::text, 'terminated'::text])),
  permissions jsonb,
  start_date date DEFAULT CURRENT_DATE,
  end_date date,
  created_at timestamp with time zone DEFAULT now(),
  deleted_at timestamp with time zone,
  CONSTRAINT service_relationships_pkey PRIMARY KEY (id),
  CONSTRAINT service_relationships_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.profiles(id),
  CONSTRAINT service_relationships_provider_id_fkey FOREIGN KEY (provider_id) REFERENCES public.profiles(id)
);

-- user_favorites
-- this table is used to store the user favorite exercises of the user
-- user favorite exercises are the exercises that the user has favorited
CREATE TABLE public.user_favorites (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  exercise_id uuid NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT user_favorites_pkey PRIMARY KEY (id),
  CONSTRAINT user_favorites_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id),
  CONSTRAINT user_favorites_exercise_id_fkey FOREIGN KEY (exercise_id) REFERENCES public.exercise_library(id)
);

-- workout_items
-- this table is used to store the workout items of the user
-- workout items are the items of the workout
CREATE TABLE public.workout_items (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  workout_id uuid NOT NULL,
  exercise_id uuid NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  weight numeric,
  reps integer,
  distance numeric,
  duration integer,
  logs jsonb,
  completion smallint NOT NULL DEFAULT '0'::smallint,
  set_type_id bigint,
  rest_time bigint DEFAULT '120'::bigint,
  CONSTRAINT workout_items_pkey PRIMARY KEY (id),
  CONSTRAINT workout_items_workout_id_fkey FOREIGN KEY (workout_id) REFERENCES public.workouts(id),
  CONSTRAINT workout_items_exercise_id_fkey FOREIGN KEY (exercise_id) REFERENCES public.exercise_library(id),
  CONSTRAINT workout_items_set_type_id_fkey FOREIGN KEY (set_type_id) REFERENCES public.worktout_set_type(id)
);

-- workout_schedules
-- this table is used to store the workout schedules of the user
-- workout schedules are the workout schedules of the user on the app
CREATE TABLE public.workout_schedules (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  template_id uuid NOT NULL,
  days ARRAY NOT NULL,
  is_active boolean NOT NULL DEFAULT true,
  CONSTRAINT workout_schedules_pkey PRIMARY KEY (id),
  CONSTRAINT workout_schedules_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id),
  CONSTRAINT workout_schedules_template_id_fkey FOREIGN KEY (template_id) REFERENCES public.workout_templates(id)
);

-- workout_sessions
-- this table is used to store the workout sessions of the user
-- workout sessions are the workout sessions of the user on the app
CREATE TABLE public.workout_sessions (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL,
  template_id uuid,
  start_time timestamp with time zone NOT NULL DEFAULT now(),
  end_time timestamp with time zone,
  location_name text,
  mood_score integer,
  notes text,
  created_at timestamp with time zone DEFAULT now(),
  deleted_at timestamp with time zone,
  CONSTRAINT workout_sessions_pkey PRIMARY KEY (id),
  CONSTRAINT workout_sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id)
);

-- workout_template_items
-- this table is used to store the workout template items of the user
-- workout template items are the items of the workout template
create table public.workout_template_items (
  id uuid not null default gen_random_uuid (),
  template_id uuid not null,
  exercise_id uuid not null,
  order_index integer not null,
  target_reps integer null,
  target_weight numeric null,
  notes text null,
  created_at timestamp with time zone not null default now(),
  updated_at timestamp with time zone not null default now(),
  rest_time integer null default 60,
  target_distance numeric null,
  target_duration integer null,
  set_type_id bigint null default '2'::bigint,
  constraint workout_template_items_pkey primary key (id),
  constraint workout_template_items_exercise_id_fkey foreign KEY (exercise_id) references exercise_library (id) on delete RESTRICT,
  constraint workout_template_items_set_type_id_fkey foreign KEY (set_type_id) references worktout_set_type (id),
  constraint workout_template_items_template_id_fkey foreign KEY (template_id) references workout_templates (id) on delete CASCADE
) TABLESPACE pg_default;
create index IF not exists idx_workout_template_items_created_at on public.workout_template_items using btree (created_at) TABLESPACE pg_default;
create index IF not exists idx_workout_template_items_template_id on public.workout_template_items using btree (template_id) TABLESPACE pg_default;
create index IF not exists idx_workout_template_items_exercise_id on public.workout_template_items using btree (exercise_id) TABLESPACE pg_default;
create index IF not exists idx_workout_template_items_order on public.workout_template_items using btree (template_id, order_index) TABLESPACE pg_default;
create trigger update_workout_template_items_updated_at BEFORE
update on workout_template_items for EACH row
execute FUNCTION update_updated_at_column ();

-- workout_templates
-- this table is used to store the workout templates of the user
-- workout templates are the templates on the app
CREATE TABLE public.workout_templates (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  name text NOT NULL,
  description text,
  is_public boolean NOT NULL DEFAULT false,
  status text NOT NULL DEFAULT 'published'::text,
  CONSTRAINT workout_templates_pkey PRIMARY KEY (id),
  CONSTRAINT workout_templates_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);

-- workouts
-- this table is used to store the workout records of the user
-- workouts are the workouts of the user on the app
CREATE TABLE public.workouts (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  name text,
  status text DEFAULT 'in_progress'::text,
  started_at timestamp with time zone DEFAULT now(),
  completed_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now(),
  source_template_id uuid,
  deleted_at timestamp with time zone,
  CONSTRAINT workouts_pkey PRIMARY KEY (id),
  CONSTRAINT workouts_source_template_id_fkey FOREIGN KEY (source_template_id) REFERENCES public.workout_templates(id),
  CONSTRAINT workouts_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);

-- worktout_set_type
-- this table is used to store the set types of the workout
-- set types are the types of the sets in the workout
CREATE TABLE public.worktout_set_type (
  id bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
  name text DEFAULT ''::text,
  name_zh text,
  CONSTRAINT worktout_set_type_pkey PRIMARY KEY (id)
);