--
-- PostgreSQL database dump
--

\restrict Eqm3W3siDK9rYMniKW8E82DhDYwIIYm7WTkjZ2Kg6XKKPITW7kxjqscdBVebFch

-- Dumped from database version 16.15
-- Dumped by pg_dump version 16.15

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.detail_transaksi DROP CONSTRAINT IF EXISTS "FK_f95375947400d3da46d01a4cddf";
ALTER TABLE IF EXISTS ONLY public.konsultasi DROP CONSTRAINT IF EXISTS "FK_ed8562f36aa3e5717959142d4c1";
ALTER TABLE IF EXISTS ONLY public.rekomendasi_kb DROP CONSTRAINT IF EXISTS "FK_ed79b079a948a2b0cc4017e4fdf";
ALTER TABLE IF EXISTS ONLY public.catatan DROP CONSTRAINT IF EXISTS "FK_ecaaae35eeb9ccc3fbc301a7668";
ALTER TABLE IF EXISTS ONLY public.rekomendasi_kb DROP CONSTRAINT IF EXISTS "FK_ea9491ef730dc88c964fbc253fa";
ALTER TABLE IF EXISTS ONLY public.transactions DROP CONSTRAINT IF EXISTS "FK_e9acc6efa76de013e8c1553ed2b";
ALTER TABLE IF EXISTS ONLY public.story DROP CONSTRAINT IF EXISTS "FK_cac14a7871997a849f8fc2dd20c";
ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS "FK_b23c65e50a758245a33ee35fda1";
ALTER TABLE IF EXISTS ONLY public.recommendation_transactions_detail DROP CONSTRAINT IF EXISTS "FK_ac592a99e7f3d07ee6a30aa64f2";
ALTER TABLE IF EXISTS ONLY public.catatan DROP CONSTRAINT IF EXISTS "FK_8cde9569508a0f18f397f05350b";
ALTER TABLE IF EXISTS ONLY public.users_kb DROP CONSTRAINT IF EXISTS "FK_88e434b22f1a9e2bb7df45771c0";
ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS "FK_87b8888186ca9769c960e926870";
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS "FK_8733a0b426949685fdfbece2545";
ALTER TABLE IF EXISTS ONLY public.detail_transaksi DROP CONSTRAINT IF EXISTS "FK_75c9ea9f79e9ee02c0ece0899e8";
ALTER TABLE IF EXISTS ONLY public.kb DROP CONSTRAINT IF EXISTS "FK_62c39c9bf267f3f4db4eb62cfcb";
ALTER TABLE IF EXISTS ONLY public.screenings DROP CONSTRAINT IF EXISTS "FK_5ad7a65320c3c6484b9c205c1ea";
ALTER TABLE IF EXISTS ONLY public.story DROP CONSTRAINT IF EXISTS "FK_589357d02407f12acd53c87d53f";
ALTER TABLE IF EXISTS ONLY public.konsultasi DROP CONSTRAINT IF EXISTS "FK_562c4122752abdce2c37d88e827";
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS "FK_503ce7a7c8eb3a9b82e13b81de6";
ALTER TABLE IF EXISTS ONLY public.refresh_tokens DROP CONSTRAINT IF EXISTS "FK_3ddc983c5f7bcf132fd8732c3f4";
ALTER TABLE IF EXISTS ONLY public.users_kb DROP CONSTRAINT IF EXISTS "FK_2e0d5c5b934e1ef06b6e88f5fde";
ALTER TABLE IF EXISTS ONLY public.rekomendasi_kb DROP CONSTRAINT IF EXISTS "FK_18b172da3c3e0d8e7e63052cdcb";
ALTER TABLE IF EXISTS ONLY public.role_permissions DROP CONSTRAINT IF EXISTS "FK_178199805b901ccd220ab7740ec";
ALTER TABLE IF EXISTS ONLY public.role_permissions DROP CONSTRAINT IF EXISTS "FK_17022daf3f885f7d35423e9971e";
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS "FK_144a0bc57f50a95abf0e17989ee";
ALTER TABLE IF EXISTS ONLY public.transactions DROP CONSTRAINT IF EXISTS "FK_035e6dff84d8a3df6c3328cf147";
DROP INDEX IF EXISTS public."IDX_c685d02fcd695262a5e6b8b27e";
DROP INDEX IF EXISTS public."IDX_88e434b22f1a9e2bb7df45771c";
DROP INDEX IF EXISTS public."IDX_7d0235ed487ba3b8c1dcc93634";
DROP INDEX IF EXISTS public."IDX_671960774183778cb726536806";
DROP INDEX IF EXISTS public."IDX_2e0d5c5b934e1ef06b6e88f5fd";
ALTER TABLE IF EXISTS ONLY public.modes DROP CONSTRAINT IF EXISTS "UQ_d6b70aea48bc61d29962b2b1309";
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS "UQ_97672ac88f789774dd47f7c8be3";
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS "UQ_68b61ba0fb359b93b517cf1073d";
ALTER TABLE IF EXISTS ONLY public.roles DROP CONSTRAINT IF EXISTS "UQ_648e3f5447f725579d7d4ffdfb7";
ALTER TABLE IF EXISTS ONLY public.permissions DROP CONSTRAINT IF EXISTS "UQ_48ce552495d14eae9b187bb6716";
ALTER TABLE IF EXISTS ONLY public.category_story DROP CONSTRAINT IF EXISTS "UQ_41df64fc4251c9ab0f3d953e330";
ALTER TABLE IF EXISTS ONLY public.category_story DROP CONSTRAINT IF EXISTS "PK_fc87cfab894bf722a256298ac19";
ALTER TABLE IF EXISTS ONLY public.konsultasi DROP CONSTRAINT IF EXISTS "PK_ea9b0520ad47d94af9021f41063";
ALTER TABLE IF EXISTS ONLY public.roles DROP CONSTRAINT IF EXISTS "PK_c1433d71a4838793a49dcad46ab";
ALTER TABLE IF EXISTS ONLY public.artikel DROP CONSTRAINT IF EXISTS "PK_bba1367c30e25eaba3e75f92b36";
ALTER TABLE IF EXISTS ONLY public.rekomendasi_kb DROP CONSTRAINT IF EXISTS "PK_b90bbdec34f1ecf00be4acd373b";
ALTER TABLE IF EXISTS ONLY public.catatan DROP CONSTRAINT IF EXISTS "PK_b245e854e79c6852a948a0ecfc5";
ALTER TABLE IF EXISTS ONLY public.phase DROP CONSTRAINT IF EXISTS "PK_a9cac5076fb19818ed0f871bea8";
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS "PK_a3ffb1c0c8416b9fc6f907b7433";
ALTER TABLE IF EXISTS ONLY public.transactions DROP CONSTRAINT IF EXISTS "PK_a219afd8dd77ed80f5a862f1db9";
ALTER TABLE IF EXISTS ONLY public.permissions DROP CONSTRAINT IF EXISTS "PK_920331560282b8bd21bb02290df";
ALTER TABLE IF EXISTS ONLY public.refresh_tokens DROP CONSTRAINT IF EXISTS "PK_7d8bee0204106019488c4c50ffa";
ALTER TABLE IF EXISTS ONLY public.detail_transaksi DROP CONSTRAINT IF EXISTS "PK_7bc69dab6c347500167bc63e48c";
ALTER TABLE IF EXISTS ONLY public.users_kb DROP CONSTRAINT IF EXISTS "PK_574683a61dbe7b8c7507b4c81b5";
ALTER TABLE IF EXISTS ONLY public.kb DROP CONSTRAINT IF EXISTS "PK_4795ea5c5afa31c7aed79f6896f";
ALTER TABLE IF EXISTS ONLY public.modes DROP CONSTRAINT IF EXISTS "PK_446efd5bcafbf52cb81f51d425a";
ALTER TABLE IF EXISTS ONLY public.ml_inference_models DROP CONSTRAINT IF EXISTS "PK_3816ea0132c016b79ae3a5d5208";
ALTER TABLE IF EXISTS ONLY public.screenings DROP CONSTRAINT IF EXISTS "PK_343138765d7d5a69f71b2ff7795";
ALTER TABLE IF EXISTS ONLY public.story DROP CONSTRAINT IF EXISTS "PK_28fce6873d61e2cace70a0f3361";
ALTER TABLE IF EXISTS ONLY public.role_permissions DROP CONSTRAINT IF EXISTS "PK_25d24010f53bb80b78e412c9656";
ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS "PK_23ed6f04fe43066df08379fd034";
ALTER TABLE IF EXISTS ONLY public.recommendation_transactions_detail DROP CONSTRAINT IF EXISTS "PK_238a6c3c48da513cc6b758e5583";
ALTER TABLE IF EXISTS ONLY public.questions DROP CONSTRAINT IF EXISTS "PK_08a6d4b0f49ff300bf3a0ca60ac";
ALTER TABLE IF EXISTS public.screenings ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.rekomendasi_kb ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.recommendation_transactions_detail ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.questions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.phase ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.modes ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.konsultasi ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.kb ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.detail_transaksi ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.category_story ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.catatan ALTER COLUMN id DROP DEFAULT;
DROP TABLE IF EXISTS public.users_kb;
DROP TABLE IF EXISTS public.users;
DROP TABLE IF EXISTS public.user_roles;
DROP TABLE IF EXISTS public.transactions;
DROP TABLE IF EXISTS public.story;
DROP SEQUENCE IF EXISTS public.screenings_id_seq;
DROP TABLE IF EXISTS public.screenings;
DROP TABLE IF EXISTS public.roles;
DROP TABLE IF EXISTS public.role_permissions;
DROP SEQUENCE IF EXISTS public.rekomendasi_kb_id_seq;
DROP TABLE IF EXISTS public.rekomendasi_kb;
DROP TABLE IF EXISTS public.refresh_tokens;
DROP SEQUENCE IF EXISTS public.recommendation_transactions_detail_id_seq;
DROP TABLE IF EXISTS public.recommendation_transactions_detail;
DROP SEQUENCE IF EXISTS public.questions_id_seq;
DROP TABLE IF EXISTS public.questions;
DROP SEQUENCE IF EXISTS public.phase_id_seq;
DROP TABLE IF EXISTS public.phase;
DROP TABLE IF EXISTS public.permissions;
DROP SEQUENCE IF EXISTS public.modes_id_seq;
DROP TABLE IF EXISTS public.modes;
DROP TABLE IF EXISTS public.ml_inference_models;
DROP SEQUENCE IF EXISTS public.konsultasi_id_seq;
DROP TABLE IF EXISTS public.konsultasi;
DROP SEQUENCE IF EXISTS public.kb_id_seq;
DROP TABLE IF EXISTS public.kb;
DROP SEQUENCE IF EXISTS public.detail_transaksi_id_seq;
DROP TABLE IF EXISTS public.detail_transaksi;
DROP SEQUENCE IF EXISTS public.category_story_id_seq;
DROP TABLE IF EXISTS public.category_story;
DROP SEQUENCE IF EXISTS public.catatan_id_seq;
DROP TABLE IF EXISTS public.catatan;
DROP TABLE IF EXISTS public.artikel;
DROP EXTENSION IF EXISTS "uuid-ossp";
--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: artikel; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.artikel (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    mode_kode character varying(32) NOT NULL,
    kategori character varying(100) DEFAULT 'Edukasi'::character varying NOT NULL,
    judul character varying(200) NOT NULL,
    konten text NOT NULL,
    tanggal_iso date NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.artikel OWNER TO postgres;

--
-- Name: catatan; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.catatan (
    id integer NOT NULL,
    judul character varying(150) NOT NULL,
    isi text NOT NULL,
    tindak_lanjut character varying(100) NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    pasien_id uuid NOT NULL,
    bidan_id uuid NOT NULL
);


ALTER TABLE public.catatan OWNER TO postgres;

--
-- Name: catatan_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.catatan_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.catatan_id_seq OWNER TO postgres;

--
-- Name: catatan_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.catatan_id_seq OWNED BY public.catatan.id;


--
-- Name: category_story; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.category_story (
    id integer NOT NULL,
    category_name character varying(100) NOT NULL
);


ALTER TABLE public.category_story OWNER TO postgres;

--
-- Name: category_story_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.category_story_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.category_story_id_seq OWNER TO postgres;

--
-- Name: category_story_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.category_story_id_seq OWNED BY public.category_story.id;


--
-- Name: detail_transaksi; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.detail_transaksi (
    id integer NOT NULL,
    transaksi_id uuid NOT NULL,
    pertanyaan_id integer NOT NULL,
    jawaban text NOT NULL
);


ALTER TABLE public.detail_transaksi OWNER TO postgres;

--
-- Name: detail_transaksi_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.detail_transaksi_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.detail_transaksi_id_seq OWNER TO postgres;

--
-- Name: detail_transaksi_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.detail_transaksi_id_seq OWNED BY public.detail_transaksi.id;


--
-- Name: kb; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.kb (
    id integer NOT NULL,
    kategori character varying(100) NOT NULL,
    periode character varying(100) NOT NULL,
    created_by_id uuid,
    nama character varying(100),
    efektivitas character varying(50),
    deskripsi text
);


ALTER TABLE public.kb OWNER TO postgres;

--
-- Name: kb_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.kb_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.kb_id_seq OWNER TO postgres;

--
-- Name: kb_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.kb_id_seq OWNED BY public.kb.id;


--
-- Name: konsultasi; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.konsultasi (
    id integer NOT NULL,
    topik character varying(150) NOT NULL,
    tanggal date NOT NULL,
    status character varying(20) DEFAULT 'Menunggu'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    pasien_id uuid NOT NULL,
    bidan_id uuid NOT NULL,
    waktu character varying(10) DEFAULT '09.00'::character varying NOT NULL,
    catatan text
);


ALTER TABLE public.konsultasi OWNER TO postgres;

--
-- Name: konsultasi_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.konsultasi_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.konsultasi_id_seq OWNER TO postgres;

--
-- Name: konsultasi_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.konsultasi_id_seq OWNED BY public.konsultasi.id;


--
-- Name: ml_inference_models; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ml_inference_models (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    model_key character varying(32) NOT NULL,
    display_name character varying(120) NOT NULL,
    version character varying(32) DEFAULT 'v1'::character varying NOT NULL,
    file_name character varying(255) NOT NULL,
    storage_path character varying(500) NOT NULL,
    sha256 character varying(64),
    feature_keys jsonb,
    scaler_mean jsonb,
    scaler_scale jsonb,
    is_active boolean DEFAULT false NOT NULL,
    file_size_bytes bigint DEFAULT '0'::bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.ml_inference_models OWNER TO postgres;

--
-- Name: modes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.modes (
    id integer NOT NULL,
    jenis character varying(100) NOT NULL,
    kode character varying(50),
    deskripsi character varying(255),
    aktif boolean DEFAULT true NOT NULL
);


ALTER TABLE public.modes OWNER TO postgres;

--
-- Name: modes_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.modes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.modes_id_seq OWNER TO postgres;

--
-- Name: modes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.modes_id_seq OWNED BY public.modes.id;


--
-- Name: permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.permissions (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    name character varying(100) NOT NULL,
    description character varying(255),
    "isActive" boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    deleted_at timestamp without time zone
);


ALTER TABLE public.permissions OWNER TO postgres;

--
-- Name: phase; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.phase (
    id integer NOT NULL,
    nama_fase character varying(100) NOT NULL,
    keterangan text,
    kode character varying(50),
    hari_mulai integer DEFAULT 1 NOT NULL,
    hari_selesai integer DEFAULT 5 NOT NULL
);


ALTER TABLE public.phase OWNER TO postgres;

--
-- Name: phase_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.phase_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.phase_id_seq OWNER TO postgres;

--
-- Name: phase_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.phase_id_seq OWNED BY public.phase.id;


--
-- Name: questions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.questions (
    id integer NOT NULL,
    questions character varying(255) NOT NULL,
    type character varying(20) NOT NULL,
    jenis character varying(20),
    urutan_fitur integer DEFAULT 0 NOT NULL,
    feature_key character varying(100),
    opsi character varying(255)
);


ALTER TABLE public.questions OWNER TO postgres;

--
-- Name: questions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.questions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.questions_id_seq OWNER TO postgres;

--
-- Name: questions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.questions_id_seq OWNED BY public.questions.id;


--
-- Name: recommendation_transactions_detail; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.recommendation_transactions_detail (
    id integer NOT NULL,
    transaksi_id uuid NOT NULL,
    rekomendasi text NOT NULL
);


ALTER TABLE public.recommendation_transactions_detail OWNER TO postgres;

--
-- Name: recommendation_transactions_detail_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.recommendation_transactions_detail_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.recommendation_transactions_detail_id_seq OWNER TO postgres;

--
-- Name: recommendation_transactions_detail_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.recommendation_transactions_detail_id_seq OWNED BY public.recommendation_transactions_detail.id;


--
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.refresh_tokens (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    user_id uuid NOT NULL,
    token_hash character varying(255) NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    revoked_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.refresh_tokens OWNER TO postgres;

--
-- Name: rekomendasi_kb; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rekomendasi_kb (
    id integer NOT NULL,
    tanggal_mulai date NOT NULL,
    interval_hari integer NOT NULL,
    jam_pengingat character varying(10) DEFAULT '20:00'::character varying NOT NULL,
    deskripsi text,
    catatan_bidan text NOT NULL,
    status character varying(20) DEFAULT 'Aktif'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    kb_id integer NOT NULL,
    pasien_id uuid NOT NULL,
    bidan_id uuid NOT NULL
);


ALTER TABLE public.rekomendasi_kb OWNER TO postgres;

--
-- Name: rekomendasi_kb_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.rekomendasi_kb_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.rekomendasi_kb_id_seq OWNER TO postgres;

--
-- Name: rekomendasi_kb_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.rekomendasi_kb_id_seq OWNED BY public.rekomendasi_kb.id;


--
-- Name: role_permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.role_permissions (
    role_id uuid NOT NULL,
    permission_id uuid NOT NULL
);


ALTER TABLE public.role_permissions OWNER TO postgres;

--
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    name character varying(100) NOT NULL,
    description character varying(255),
    "isActive" boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    deleted_at timestamp without time zone
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- Name: screenings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.screenings (
    id integer NOT NULL,
    jenis character varying(20) NOT NULL,
    label character varying(100) NOT NULL,
    skor integer NOT NULL,
    skor_maks integer NOT NULL,
    tingkat_risiko character varying(10) NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    user_id uuid NOT NULL
);


ALTER TABLE public.screenings OWNER TO postgres;

--
-- Name: screenings_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.screenings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.screenings_id_seq OWNER TO postgres;

--
-- Name: screenings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.screenings_id_seq OWNED BY public.screenings.id;


--
-- Name: story; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.story (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    user_id uuid NOT NULL,
    category_id integer NOT NULL,
    foto character varying,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    deleted_at timestamp without time zone,
    judul character varying(200) NOT NULL,
    konten text NOT NULL,
    is_anonim boolean DEFAULT false NOT NULL,
    jumlah_suka integer DEFAULT 0 NOT NULL,
    jumlah_simpan integer DEFAULT 0 NOT NULL
);


ALTER TABLE public.story OWNER TO postgres;

--
-- Name: transactions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.transactions (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    user_id uuid NOT NULL,
    mode_id integer NOT NULL,
    tanggal_transaksi date NOT NULL,
    tanggal_terakhir date NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    lama_siklus integer NOT NULL,
    durasi_menstruasi integer NOT NULL
);


ALTER TABLE public.transactions OWNER TO postgres;

--
-- Name: user_roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_roles (
    user_id uuid NOT NULL,
    role_id uuid NOT NULL
);


ALTER TABLE public.user_roles OWNER TO postgres;

--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    nama character varying(100) NOT NULL,
    email character varying(100) NOT NULL,
    password character varying,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    deleted_at timestamp without time zone,
    is_active boolean DEFAULT true NOT NULL,
    google_sub character varying,
    tanggal_haid_terakhir date,
    phase_id integer,
    tanggal_lahir date,
    bidan_id uuid,
    is_verified boolean DEFAULT false NOT NULL,
    no_str character varying(50),
    lokasi_praktik character varying(150),
    no_telepon character varying(20),
    mode_aktif character varying(20) DEFAULT 'menstruasi'::character varying NOT NULL,
    panjang_siklus integer DEFAULT 28 NOT NULL,
    durasi_haid integer DEFAULT 5 NOT NULL,
    pola_siklus character varying(20) DEFAULT 'Teratur'::character varying NOT NULL,
    mode_id integer
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: users_kb; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users_kb (
    kb_id integer NOT NULL,
    user_id uuid NOT NULL
);


ALTER TABLE public.users_kb OWNER TO postgres;

--
-- Name: catatan id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.catatan ALTER COLUMN id SET DEFAULT nextval('public.catatan_id_seq'::regclass);


--
-- Name: category_story id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.category_story ALTER COLUMN id SET DEFAULT nextval('public.category_story_id_seq'::regclass);


--
-- Name: detail_transaksi id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detail_transaksi ALTER COLUMN id SET DEFAULT nextval('public.detail_transaksi_id_seq'::regclass);


--
-- Name: kb id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kb ALTER COLUMN id SET DEFAULT nextval('public.kb_id_seq'::regclass);


--
-- Name: konsultasi id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.konsultasi ALTER COLUMN id SET DEFAULT nextval('public.konsultasi_id_seq'::regclass);


--
-- Name: modes id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.modes ALTER COLUMN id SET DEFAULT nextval('public.modes_id_seq'::regclass);


--
-- Name: phase id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phase ALTER COLUMN id SET DEFAULT nextval('public.phase_id_seq'::regclass);


--
-- Name: questions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.questions ALTER COLUMN id SET DEFAULT nextval('public.questions_id_seq'::regclass);


--
-- Name: recommendation_transactions_detail id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recommendation_transactions_detail ALTER COLUMN id SET DEFAULT nextval('public.recommendation_transactions_detail_id_seq'::regclass);


--
-- Name: rekomendasi_kb id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rekomendasi_kb ALTER COLUMN id SET DEFAULT nextval('public.rekomendasi_kb_id_seq'::regclass);


--
-- Name: screenings id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.screenings ALTER COLUMN id SET DEFAULT nextval('public.screenings_id_seq'::regclass);


--
-- Data for Name: artikel; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.artikel (id, mode_kode, kategori, judul, konten, tanggal_iso, created_at, updated_at) FROM stdin;
071a3b4f-475b-4185-964a-f941d06b5ae3	promil	Siklus	promilku	selama 2 tahun berhasil	2026-12-27	2026-12-27 15:51:39.340007+00	2026-12-27 15:51:39.340007+00
\.


--
-- Data for Name: catatan; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.catatan (id, judul, isi, tindak_lanjut, created_at, pasien_id, bidan_id) FROM stdin;
1	Kontrol PCOS	Disarankan pemeriksaan lanjutan dan menjaga pola makan.	Kontrol 2 minggu lagi	2026-12-27 11:34:16.988816	f28ae390-139f-436f-9912-89689e855fd8	806eec9a-5a01-45e0-9e3f-e5080429edbb
2	Perbanyak ollahraga	tiap pagi peregangan badan	Perbaiki Pola Hidup	2026-12-27 11:38:19.102547	f28ae390-139f-436f-9912-89689e855fd8	806eec9a-5a01-45e0-9e3f-e5080429edbb
\.


--
-- Data for Name: category_story; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.category_story (id, category_name) FROM stdin;
1	Promil
2	Menstruasi
3	PCOS
4	Kontrasepsi
5	Umum
\.


--
-- Data for Name: detail_transaksi; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.detail_transaksi (id, transaksi_id, pertanyaan_id, jawaban) FROM stdin;
\.


--
-- Data for Name: kb; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.kb (id, kategori, periode, created_by_id, nama, efektivitas, deskripsi) FROM stdin;
2	Pil KB	Setiap hari	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	Pil KB	90%	minum tiap hari sekali
3	Barier	y	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	kondom	80%	
\.


--
-- Data for Name: konsultasi; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.konsultasi (id, topik, tanggal, status, created_at, pasien_id, bidan_id, waktu, catatan) FROM stdin;
1	Evaluasi screening PCOS	2026-12-27	Menunggu	2026-12-27 12:53:35.478476	f28ae390-139f-436f-9912-89689e855fd8	806eec9a-5a01-45e0-9e3f-e5080429edbb	09.00	\N
\.


--
-- Data for Name: ml_inference_models; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ml_inference_models (id, model_key, display_name, version, file_name, storage_path, sha256, feature_keys, scaler_mean, scaler_scale, is_active, file_size_bytes, created_at, updated_at) FROM stdin;
9c120a9a-cfb3-422b-8f1f-f66c10112f12	tespek	Screening Risiko PCOS	v1798388728685	v1798388728685_model_ovulla_svm_linear.onnx	D:\\5A-Semester 5\\Ovulla\\ovulla-backend\\models\\tespek\\v1798388728685_model_ovulla_svm_linear.onnx	fd537d616cfa2c32bf208b4ca6f7a5ed034dca7e258e3dbf133c1e6e2a18e9db	["kista_ovarium", "mood_swing_haid", "stres_mental", "insomnia", "bmi"]	\N	\N	t	3004	2026-12-27 16:25:28.689819+00	2026-12-27 16:25:28.689819+00
\.


--
-- Data for Name: modes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.modes (id, jenis, kode, deskripsi, aktif) FROM stdin;
1	perencanaan kehamilan	\N	\N	t
2	pencegahan kehamilan	\N	\N	t
3	menstruasi	\N	\N	t
\.


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.permissions (id, name, description, "isActive", created_at, updated_at, deleted_at) FROM stdin;
c3aa2d09-9fd0-4555-b867-a71888527683	kb.read	Baca data KB	t	2026-12-19 09:57:10.958681	2026-12-19 09:57:10.958681	\N
82b60b04-547e-4337-84c6-72ae55901743	kb.manage	Kelola data KB	t	2026-12-19 09:57:10.958681	2026-12-19 09:57:10.958681	\N
24eb2bbe-4b35-4b2e-811a-8b875a1f4267	user.manage	Kelola user dan role	t	2026-12-19 16:41:11.161264	2026-12-19 16:41:11.161264	\N
750f2691-1564-45ae-a6c8-72cb67d99793	fase.read	Baca data fase	t	2026-12-21 16:49:31.658151	2026-12-21 16:49:31.658151	\N
fd00bad9-e8de-487a-85f9-649035b50ad9	fase.manage	Membuat, mengubah, dan menghapus data fase	t	2026-12-21 16:50:03.557714	2026-12-21 16:50:03.557714	\N
85046342-9a07-437b-b880-27627f98e6f4	screening.read	\N	t	2026-12-27 10:29:47.067548	2026-12-27 10:29:47.067548	\N
d0af0991-1c4d-433d-9a63-0556ea065662	pasien.read	\N	t	2026-12-27 11:03:59.460081	2026-12-27 11:03:59.460081	\N
7ef1b3d7-0e32-414f-86ac-0dfc7d02c1e1	catatan.read	\N	t	2026-12-27 11:29:24.382148	2026-12-27 11:29:24.382148	\N
cdb2bd6b-0679-4aee-9570-9ff6da8941dd	catatan.create	\N	t	2026-12-27 11:29:31.383346	2026-12-27 11:29:31.383346	\N
534fafbb-1bc6-4239-a38b-b153ad1eaf16	konsultasi.read	\N	t	2026-12-27 12:49:03.199539	2026-12-27 12:49:03.199539	\N
dd09a1c8-31a5-41fd-a18c-37dc8b74835a	konsultasi.manage	\N	t	2026-12-27 12:49:13.143895	2026-12-27 12:49:13.143895	\N
b3a9fbb5-6808-488b-b0f5-502d4e78cb2c	rekomendasi.read	\N	t	2026-12-27 13:16:43.517223	2026-12-27 13:16:43.517223	\N
6a86210f-dd8a-4243-845e-7d9b026244af	rekomendasi.manage	\N	t	2026-12-27 13:16:52.72737	2026-12-27 13:16:52.72737	\N
d213e64f-07cf-445c-bf83-b9f9464db4f3	artikel.manage	\N	t	2026-12-27 15:47:35.466221	2026-12-27 15:47:35.466221	\N
46d046d8-b3c8-495f-b4a1-c496b7b152b6	ml-models.manage	\N	t	2026-12-27 16:14:19.930518	2026-12-27 16:14:19.930518	\N
\.


--
-- Data for Name: phase; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.phase (id, nama_fase, keterangan, kode, hari_mulai, hari_selesai) FROM stdin;
2	Folikular	Fase persiapan tubuh sebelum pelepasan sel telur.	\N	1	5
3	Ovulasi	Fase pelepasan sel telur matang (masa subur).	\N	1	5
4	Luteal	Fase setelah ovulasi menuju siklus menstruasi berikutnya.	\N	1	5
1	Menstruasii	Fase awal siklus ketika lapisan dinding rahim luruh		1	5
\.


--
-- Data for Name: questions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.questions (id, questions, type, jenis, urutan_fitur, feature_key, opsi) FROM stdin;
1	apakah anda mempunyai trauma masa kecil?	yes/no	\N	0	\N	\N
2	apakah anda mengkonsumsi minuman beralkohol?	yes/no	\N	0	\N	\N
3	apakah anda merokok?	yes/no	\N	0	\N	\N
4	berapa tinggi badan anda?	angka	\N	0	\N	\N
5	berapa berat badan anda?	angka	\N	0	\N	\N
\.


--
-- Data for Name: recommendation_transactions_detail; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.recommendation_transactions_detail (id, transaksi_id, rekomendasi) FROM stdin;
\.


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.refresh_tokens (id, user_id, token_hash, expires_at, revoked_at, created_at) FROM stdin;
c304568d-bb9c-49f5-aa1e-7b08812ec6d3	806eec9a-5a01-45e0-9e3f-e5080429edbb	cb664d0aa845d6afdc8a5704b167451ff8634df74346ede5c8291060c7cea05c	2026-12-23 20:42:17.405	\N	2026-12-16 13:42:17.41112
45f6ab48-3d04-4274-b232-fc3259d43908	f28ae390-139f-436f-9912-89689e855fd8	fa1411dc39c84f92c72b00e3c0e74dd7e4076a362563c34b76049d50677b5c7a	2026-12-24 05:09:21.81	\N	2026-12-16 22:09:21.811659
f4362d04-cbc3-4567-9a65-3909b3eebb30	806eec9a-5a01-45e0-9e3f-e5080429edbb	1474a32c4f0a0b7550661bbd7c47e875f122dcc7635572a5f45d41238bc313d8	2026-12-24 11:44:19.582	\N	2026-12-17 04:44:19.587893
b5b7adec-d766-478b-8c26-845ffcfe0db4	806eec9a-5a01-45e0-9e3f-e5080429edbb	331c4f86295fc41174697dd27ab5c89bac672b0b0c15c490a2c94b28efaddc3e	2026-12-26 09:24:44.087	\N	2026-12-19 02:24:44.090797
1882404d-1d16-45a4-83af-4ddde1378f76	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	9c2c58a6cacfc71b40db265ef2fb02dbd5425b894c6875ba48eb61c6af4588cb	2026-12-26 10:04:28.799	\N	2026-12-19 03:04:28.805499
15e440e2-260f-43e3-b212-b3a7afe50047	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	c5b99c9181ad6bed7f6d3be2a81c3ab2c26f668a420785c6f91d901140dd23f7	2026-12-26 10:17:03.406	\N	2026-12-19 03:17:03.413904
9159aa73-004b-4cdf-aa5e-b05b6d2a5796	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	8c06268b32e2dfee375a5ac63f51e395fe169e35888c928331813c57827fa75f	2026-12-26 15:13:03.28	\N	2026-12-19 08:13:03.285124
185c70ca-8f14-4f64-86cb-ac0a845ba67f	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	a4f199953d0f8fda6bb9648f6a464ff689457351d3ca35177940320ee6141765	2026-12-26 15:21:48.19	\N	2026-12-19 08:21:48.196282
2b3f4482-0bf8-469f-b309-a2c51d734184	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	efa22e11959bce61786921fb136be12e57b7f64475ff0bc1e37e853f526b042d	2026-12-26 15:59:41.11	\N	2026-12-19 08:59:41.116434
bf535ab7-50b7-497f-a7df-e26a13e34788	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	11d82d98cd02a0b52c8ce45408cfe2300e5fe2a8a0c8a5197df3a0c899c4e5ff	2026-12-26 16:41:46.819	\N	2026-12-19 09:41:46.824368
130fde0a-c4f5-4785-8524-2028065ca1fc	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	6d8c2756929ca69c0da1778b4de17d0cda8a3639397b288dc5f967d94763ac2c	2026-12-26 17:03:07.447	\N	2026-12-19 10:03:07.449638
88899ed1-a046-4be7-8e02-b06e2cb83be7	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	71972247945ae4fee692562fc2c1277eae07bae62492093307cf435891c4fa72	2026-12-26 17:06:19.265	\N	2026-12-19 10:06:19.26778
1eda4fa3-6ab7-4e0d-8661-4423f85bff68	806eec9a-5a01-45e0-9e3f-e5080429edbb	1cdced9ec2e9d788b50c313b6c12cd7955c8f8f2181088d1de76743f2193d44b	2026-12-26 17:06:37.84	\N	2026-12-19 10:06:37.841997
d5989cb5-a661-4b66-b8c8-38a563234060	806eec9a-5a01-45e0-9e3f-e5080429edbb	fe0e9bb470a0b76c2f279bbe70ed0e3030e2e8d68d2f48004d9cf3252dd7f127	2026-12-27 03:47:27.47	\N	2026-12-19 20:47:27.474695
21b994f6-9859-444a-90cc-6fe9d860f0bf	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	902a01c7671f9bff5624efb3b1e39f5000daeb719c96df992cf45d312028714f	2026-12-27 03:54:48.613	\N	2026-12-19 20:54:48.615156
5dd4e60b-ae10-4922-892b-6e90988f379a	f28ae390-139f-436f-9912-89689e855fd8	eea3c1d8778a6316ec2374b93e1ac546f71ba3b7ff34c5187e0908693ab459ac	2026-12-27 03:56:43.017	\N	2026-12-19 20:56:43.017565
7f211f48-233b-4c1c-b5f2-bd218b67d3f7	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	e76f21ee176753a631801c31e1e5ce21d2779472bcd9ebed171500534bb10500	2026-12-27 03:58:09.627	\N	2026-12-19 20:58:09.628967
59c42369-6684-4193-a7f3-285e13754a5f	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	d1e79a16faa481e3f7499c296c91fbd9108ef745d0da7da194de0e347f95f300	2026-12-27 04:26:46.48	\N	2026-12-19 21:26:46.485206
d81c3243-656a-4362-8cc5-ca364668e5cb	806eec9a-5a01-45e0-9e3f-e5080429edbb	595758273ef3a1338c5c26d95c0f5c6b1b980410aba306e1b7b156a6a2fb8ed9	2026-12-28 23:40:55.257	\N	2026-12-21 16:40:55.26221
262855d0-33d7-427e-a729-3f63c7598d94	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	e34c96bfe0b42bf85d637167afd2b9413909c26eccfd13e0bb3e70be1e2147e3	2026-12-28 23:45:47.932	\N	2026-12-21 16:45:47.934191
10683c5e-b039-4c28-aea2-7bfa9436917b	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	35225bddcbce60b70d1b599c8a80a2563281ec7ddf485cbde4c853ad365e9e50	2026-12-28 23:49:17.382	\N	2026-12-21 16:49:17.387816
45951e65-a845-4ad3-b8b6-c119ac7d3640	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	37091ed61730c9f5633d72dbc270334fc0490f05a74165fe3a3120b3b0fe4042	2026-12-28 23:54:30.597	\N	2026-12-21 16:54:30.601645
402b6659-9706-46ff-acc6-d7fa359f38f6	f28ae390-139f-436f-9912-89689e855fd8	995479879f5a19a25f70f64a942b54fb0cd28f0d9c315ab1aad8445c38795832	2026-12-28 23:54:59.909	\N	2026-12-21 16:54:59.910575
ce39708f-c19c-4e97-ad16-dd20db711894	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	096adb01c9c56da9b10cd273e10edf09cb99da2e0f657915a511e50a560cc1c1	2026-12-28 23:56:38.387	\N	2026-12-21 16:56:38.388533
87ad4794-c8fd-4dd3-9d69-2db773d24e0a	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	1f7ffecd0dabd7a946fd5001190b1a6cad3966376693fcd7cdfcb2109dc93344	2026-12-29 00:00:43.478	\N	2026-12-21 17:00:43.479912
fad2a2f5-e03a-4cf0-ad2a-00abbc17d456	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	f4e201ac0b1f6d0a07eca31e0bc2b88d0634307acfc84a95a12dcb1be76b36dc	2026-12-29 00:02:44.479	\N	2026-12-21 17:02:44.48241
6927ff7a-18a0-4a8d-9e9e-5b4733860ff6	806eec9a-5a01-45e0-9e3f-e5080429edbb	1afcbf609c98c404b4c3d4f7ce5637634c4279636743a5fc8c6b02748e2dc6aa	2027-01-01 06:56:50.155	\N	2026-12-24 23:56:50.162011
a8fc1878-e965-4204-bf51-bc2f6b65a06d	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	c7da094a19f63aeb69e326f231b2c7d47e18b545b9f7fd48985821f0a4e52166	2027-01-03 14:19:40.081	\N	2026-12-27 07:19:40.08456
ab593f77-3164-4f26-a540-9253c5024350	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	79ee64dd3b18a4629593f2bb2f159c7dd0c4b67caa9c943876f002dbc9c00eb9	2027-01-03 15:29:16.753	\N	2026-12-27 08:29:16.757881
7a047ef6-49d0-4f56-8ed4-426aa777de43	806eec9a-5a01-45e0-9e3f-e5080429edbb	31bd74e661b82f05cedf8fba356fdc316935b1ecb22ca7d57f9468f31c3199a6	2027-01-03 15:29:56.418	\N	2026-12-27 08:29:56.418958
5fd996a5-ec1c-4d24-8865-ec2193e718ca	806eec9a-5a01-45e0-9e3f-e5080429edbb	888e744a670d31c355fa6988fdf28fcd95075e49e1ebfefd9617b1b965cccd68	2027-01-03 15:32:21.762	\N	2026-12-27 08:32:21.762958
438c750d-5438-46fe-bfe1-1e2a7a4b5cd2	806eec9a-5a01-45e0-9e3f-e5080429edbb	a0c6ca4e978724d376a35f5f0560d3d47ecf7d5eb72d0374ad372acbfabc5761	2027-01-03 16:57:15.643	\N	2026-12-27 09:57:15.65042
2799668f-5ed2-45d8-9719-9939e39172b8	806eec9a-5a01-45e0-9e3f-e5080429edbb	382cc596a19d1e539dda9441446f403d74a8748c35f6b5eeeaff4b813ba0eca8	2027-01-03 16:57:27.103	\N	2026-12-27 09:57:27.10443
d051a03e-823a-4acd-b5cd-76e6daf17b58	806eec9a-5a01-45e0-9e3f-e5080429edbb	5737385dcc7201880e21bb30b96c5f51e860f1ad949691c92a7cdfc7e0b27982	2027-01-03 16:58:16.707	\N	2026-12-27 09:58:16.710018
fd3bb582-4248-4309-83b8-b8ae3b551a56	806eec9a-5a01-45e0-9e3f-e5080429edbb	2f35d34a3cd8a1ec7b606316ec8e923461b1f59669f306dcdb1119755900c0dc	2027-01-03 17:00:03.54	\N	2026-12-27 10:00:03.5415
6f579326-d82d-4d71-813e-6fb02038dc54	806eec9a-5a01-45e0-9e3f-e5080429edbb	1429a3c1baf67414dc36506e13456b3162c41078113bb7bc78b5071da9eac1b9	2027-01-03 17:00:08.588	\N	2026-12-27 10:00:08.590676
82fd64a1-147f-4e0d-8d0d-a0fd0421fb07	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	aa4b55a9cda49f88b67efd0915fa27327f4b9bb2584a18e5d0f389e57cc18417	2027-01-03 17:00:49.076	\N	2026-12-27 10:00:49.078535
ecd8639f-4dce-4916-a134-e0952bb57bee	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	d0da9600f879e6eac7b1ac8d5e000aef681dbb8cef7ceb8cc24a206a53df897b	2027-01-03 17:00:59.14	\N	2026-12-27 10:00:59.14133
2cebd438-9ed5-4fe6-bed5-9ff5dcda4b8d	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	dd02688c1e306418b386c6fdc0f9694f846c84c40b7984c9129793cc773f6f84	2027-01-03 17:01:00.427	\N	2026-12-27 10:01:00.428754
df3a977e-4d5d-42af-afa9-968dd286b41d	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	60a659d630413dc61f1354678d4d15ccb5c8a96d97027230fcb4f29527c3707d	2027-01-03 17:01:03.135	\N	2026-12-27 10:01:03.136943
e1601f16-a69a-4f02-9ab7-ae815980a73e	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	d409da739f9633c071198cfe8a2bdd98e362fb39ab66ded7a516f11abf8eac81	2027-01-03 17:04:07.499	\N	2026-12-27 10:04:07.501627
2631f9b9-298f-4210-b31b-70e46d14c1dd	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	981ae8b8f63d2fefefcc011278c58b24ca43ab81eeb551167c1b4784cc334154	2027-01-03 17:04:10.166	\N	2026-12-27 10:04:10.169052
331834b8-331d-4dd1-971b-69dff8daff36	806eec9a-5a01-45e0-9e3f-e5080429edbb	a964dab034b0b7cc699dc6ae96e57a3198a5be16b0e51fd528ed1076e2224afc	2027-01-03 17:04:34.335	\N	2026-12-27 10:04:34.340158
cf87f9fc-d94f-4517-a624-70d346794abf	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	191e98857fa1a109329ae224fcd6ec961aea8a87eac567fa717b2e805a29653c	2027-01-03 17:04:39.898	\N	2026-12-27 10:04:39.900166
30e750bc-8283-42e6-9bfa-ca319020d1c8	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	7a31ef41a139ec10a211cca6c4b0dd029bb65e3d0ad111ff55b393cfcad64fce	2027-01-03 17:05:02.739	\N	2026-12-27 10:05:02.740929
fc318ed0-799b-4ff9-aa08-4de2e934e0cf	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	5cdd8125783cc58632285d167f4b7b632e10df1609ab0ac7edd0109621c54625	2027-01-03 17:12:00.911	\N	2026-12-27 10:12:00.912596
1b819363-9360-4ad1-bb73-28cfef3541b5	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	955e0e9f9ce02bbf374ce1cc8f6a9083823c0b5d6fc6b387a9efc36f01d04f58	2027-01-03 17:15:43.794	\N	2026-12-27 10:15:43.800234
2e375322-0c2f-454b-9bcc-a69033fa56f7	806eec9a-5a01-45e0-9e3f-e5080429edbb	c98b9d5427b95beac8506d8ca54c68bfc93c0b7f3d04a61850a821e8e53c73f3	2027-01-03 17:16:32.32	\N	2026-12-27 10:16:32.322411
4a0cea85-f574-4858-98c4-2f3fc108fb5c	806eec9a-5a01-45e0-9e3f-e5080429edbb	c80e488f90ad9f961ade0004697d477229c8f22ac7dbe8384a4bed5737ea7c27	2027-01-03 17:16:47.058	\N	2026-12-27 10:16:47.060344
f319ec1a-1959-47be-9972-61d514a267c5	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	1b6d22ba1ca13864ab8d619c92226840c8128bd4c122de325db3c9d87a565327	2027-01-03 17:29:06.596	\N	2026-12-27 10:29:06.600823
d0bfcde3-ff47-4499-8a21-2e5a0bbc9803	806eec9a-5a01-45e0-9e3f-e5080429edbb	0ad67f32f2b525140701c5c01ab8801479a0543f70f59ac772078c910aef0d52	2027-01-03 17:35:37.388	\N	2026-12-27 10:35:37.389914
00bf95e9-f761-4216-80cb-45c97dd8ec7d	806eec9a-5a01-45e0-9e3f-e5080429edbb	feba1ac930a4c3ccf524380210ca2ba7697483579eb7c74a328c44276920e9f8	2027-01-03 17:41:25.126	\N	2026-12-27 10:41:25.127596
8e725102-073c-4074-a7d4-61b31b1fecb9	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	2f9e0c27acd8bc0b66dcc4e5d255efdf7b3d3463cc0276be1918f842ca05fd8c	2027-01-03 18:03:48.965	\N	2026-12-27 11:03:48.970587
21abcca9-fc93-45d0-aa56-c814997177cd	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	c1c2ec79bc48e4faf69e27e4a7a050042eb76f4ef2e229bc3dd5f6daed9b4d01	2027-01-03 18:05:39.507	\N	2026-12-27 11:05:39.509786
ad421119-1beb-4f27-9897-9ab248f84022	806eec9a-5a01-45e0-9e3f-e5080429edbb	8d5d09fa16461cc4afe748d2113f0eb8303853c9a470ee6394fafadacf1dc0ca	2027-01-03 18:07:02.83	\N	2026-12-27 11:07:02.832
ccde8b7b-885a-4ad0-953f-29c16021dd25	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	e2c31cef76089cd29f66a8e377c0164c6755c5c93330c870ed20a1490cb7bc61	2027-01-03 18:10:43.367	\N	2026-12-27 11:10:43.369755
b0ae1f20-bf3d-4d25-bbbc-9f2e116d3f7f	806eec9a-5a01-45e0-9e3f-e5080429edbb	3c5e0cd24da6f1ffb69603c348c4a7eeadb64eb360649a2bf232d6f81bbf8265	2027-01-03 18:13:06.825	\N	2026-12-27 11:13:06.827332
aa21080b-1003-4c92-aaa0-ec0e1e06510a	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	dbcadf5bdc1780b41442aa300c5617226198d32d07d157e21dcedc6dda866383	2027-01-03 18:18:22.61	\N	2026-12-27 11:18:22.616818
575f2b5f-f11d-4dd0-a3e0-872775169caa	806eec9a-5a01-45e0-9e3f-e5080429edbb	99cfd29e81acb2d876f3625c1b94c33646a9b6441a89f6ee34d753ef2cf03b9a	2027-01-03 18:19:41.062	\N	2026-12-27 11:19:41.064888
d5b78fcb-3946-47cf-bdc9-09395a54dfe1	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	ad8cbee0a5b4308bfd2ae92d48c63697f8bbb5e4c21c7fe23b6b864f955a6f2c	2027-01-03 18:28:44.744	\N	2026-12-27 11:28:44.749732
324d9d33-045e-45a7-8275-d99e6a478ed2	806eec9a-5a01-45e0-9e3f-e5080429edbb	1218166e919ca28bf70bf2981c5d854a52739f836e237b8166ae2d71459de28e	2027-01-03 18:32:11.021	\N	2026-12-27 11:32:11.02228
7e6e0c04-4b24-468f-bb0a-3c613422c616	806eec9a-5a01-45e0-9e3f-e5080429edbb	4e2a38b105ca354ad94898d52f9b4902460ec1147c3a57f7369d55f5f02dde73	2027-01-03 18:36:11.884	\N	2026-12-27 11:36:11.887016
6f8b84bc-e7dd-49bd-aa11-ef1ea28ef251	f28ae390-139f-436f-9912-89689e855fd8	b9ac3fa9e3e59b1329d383ef8bf458209c155f0f1da9b0a9dbd7cc0b4f64570e	2027-01-03 18:41:18.743	\N	2026-12-27 11:41:18.749401
055318bd-e0a7-4c05-8684-72a3c3d15d6f	f28ae390-139f-436f-9912-89689e855fd8	ed2757369dba76a3e61b45a385ffb5e4670f84992f3ac83919b43e8f9fd0a974	2027-01-03 18:52:17.668	\N	2026-12-27 11:52:17.674401
9d70e5cf-b56b-44d8-a672-52ad6db1f43d	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	3a920fea731f7c9ce958fbda0097767eff65bf7ca2852c577ca589a6bb6b30f2	2027-01-03 18:53:03.053	\N	2026-12-27 11:53:03.054352
8bbdaa1c-71a3-4a3d-9a79-ea2a6b6d9b34	806eec9a-5a01-45e0-9e3f-e5080429edbb	a2dde5c6d00affd9aca0455f9cc50c81431de1ea41f154a9291aac1a269c15cb	2027-01-03 18:57:27.862	\N	2026-12-27 11:57:27.865351
40713193-3fc9-4a1b-bfa3-5c7a67cf0ca9	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	39e50616d7d9f9bf32c495e19839a5563aec27358112a89b9d5d4832c9854638	2027-01-03 19:00:42.496	\N	2026-12-27 12:00:42.501312
b0f10a78-3f07-4034-ad1f-1c2eb8e75719	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	b93034e44269208d62bc06047fc095db27a4fe5004586315e72ba1fbb37a872f	2027-01-03 19:07:43.149	\N	2026-12-27 12:07:43.154444
41d20100-2dcf-4386-be46-abbf907c60d3	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	6fb2ba837a9bc0b5d3064f24458bd68edeec9701ad23eb1614f47999ec72cbdf	2027-01-03 19:10:03.605	\N	2026-12-27 12:10:03.607433
13fcaad3-677f-4ffb-adfa-a7ae2b076dd6	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	0a78faf426e8f9b92c6d211614d2ed2c01f0cdcdc1d8291dfb3a040e611be940	2027-01-03 19:12:39.262	\N	2026-12-27 12:12:39.263294
376839f4-3919-407a-bd4c-951df7882eb7	74c1f195-1a6e-4f29-adf2-21bc0596e1b9	ec7cd6d6443053697787ecab7da9e21cb0eb14b3e1a28dbac2e79c7d917c7ccb	2027-01-03 19:25:29.527	\N	2026-12-27 12:25:29.527394
cb263669-4f83-4a8a-a2af-e1fa32bbb3f1	74c1f195-1a6e-4f29-adf2-21bc0596e1b9	6bcd78d79b9bffd485c658c24a5eca860ca10ad9bcb4cd1aae653e9ba13c95d4	2027-01-03 19:31:44.004	\N	2026-12-27 12:31:44.010134
d82cdcab-fab9-4972-8843-6a1b9fbe0893	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	7618f92c4e70c99a7d5f4aa7b479245db4511f6596d5b0650c0e3a475cfe3f50	2027-01-03 19:31:57.113	\N	2026-12-27 12:31:57.113701
a9f86814-657f-4c53-bf18-4aba51563ae3	806eec9a-5a01-45e0-9e3f-e5080429edbb	62d55b6313308604b09662e6da0d862f6e4c1ca16c0bb50016178ec2a5b1be2d	2027-01-03 19:43:07.356	\N	2026-12-27 12:43:07.360558
e778177a-99bb-44af-9836-f67e8a21f91a	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	00739c1590596eaf14a6d6ec7484e6a63223a16d4be7ccf40d66f442aca8b5d3	2027-01-03 19:48:53.753	\N	2026-12-27 12:48:53.758614
e265d6db-9621-473e-abd8-deb3d861b13d	806eec9a-5a01-45e0-9e3f-e5080429edbb	8b02b3151e442da6708934e8a85f80e0a8af1151b80e52b8aac7ee2d812dd033	2027-01-03 19:52:10.701	\N	2026-12-27 12:52:10.702123
12652148-1e2a-4a78-8c72-cc95902912b4	806eec9a-5a01-45e0-9e3f-e5080429edbb	ef75384b8f4989f573e2d69266e8bff291010ae13fd0c12200dd620692134e03	2027-01-03 19:57:36.555	\N	2026-12-27 12:57:36.558564
fb632100-0df1-4f41-b64c-61ea84ff4232	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	4ad7e83caea13b54dde391518fbb91c3e55f77d73e57102e49975e98bd92a2d1	2027-01-03 20:05:42.724	\N	2026-12-27 13:05:42.726135
6e03091e-2163-4bc5-baf6-f0bd997fd8e4	806eec9a-5a01-45e0-9e3f-e5080429edbb	52c24e7a32ebe13ec03c957704298c617fa0d115a2c8e340ef0aba2097b31b0f	2027-01-03 20:09:49.604	\N	2026-12-27 13:09:49.607256
cf16f326-8e8e-478d-999a-8b8f65444fbf	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	385962142dedc82e1fec753c2a694837ed40cccf5fc4f143c07135eb45a46dbe	2027-01-03 20:15:30.5	\N	2026-12-27 13:15:30.504357
3d9278d4-1b33-4835-b341-629857152b7e	806eec9a-5a01-45e0-9e3f-e5080429edbb	a2435c44a1576933254fe06e06786a8a52fa84525c6a1d9e934f7c118ecf2295	2027-01-03 20:19:04.765	\N	2026-12-27 13:19:04.767143
485c6a00-fad4-4051-95dd-3c59eedcbd81	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	9b5f476cd8d2414b65186fc2a9530ce4ef2f8be1dfbb9eaba6db7c18ef019743	2027-01-03 20:25:43.448	\N	2026-12-27 13:25:43.449575
29298670-621b-43c0-bf74-0b47c5fc177c	806eec9a-5a01-45e0-9e3f-e5080429edbb	460c4a890ca5583df64ecef5197bce7fd6159e7f64c8f2668e99e862a6b9a318	2027-01-03 20:31:43.113	\N	2026-12-27 13:31:43.116684
ded45ad2-a3c2-4c69-8fbd-87ab3e4795d0	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	e93423a2e56495e71333e1a24c14e34ca1fcaed5a6c25ef2810afda5ac87d15b	2027-01-03 20:31:51.584	\N	2026-12-27 13:31:51.586716
419e8407-fc3f-4bee-b054-8859e97a635c	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	55e9f97b7b4169ce21053149950c5734acc33bcc91f46de8de5654ab9345cdc2	2027-01-03 20:47:17.969	\N	2026-12-27 13:47:17.975168
f163e206-5b98-466a-8676-8a050367e0c7	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	13f4d5a6b5b8e4ebb1cd4435c3b958a8fb641596e934f6db8a7d2f4167a99ebb	2027-01-03 20:47:33.908	\N	2026-12-27 13:47:33.909044
e83797b7-a362-416e-a8f8-18aef3c2a748	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	ee3ece3bd80364044844869f254510f981dc19ff2b5e234a26d54995e4589975	2027-01-03 21:03:43.73	\N	2026-12-27 14:03:43.734142
6e7f707f-2ace-4178-8630-951045296ee2	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	b83ee9aacc7c83477cf10845f07e568d2afacc0402d00e58488b4c7c6335cc37	2027-01-03 21:06:24.802	\N	2026-12-27 14:06:24.805288
552ddc2f-39c6-4288-8367-09554d4d6fb9	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	4f76efd8cf656b6714836738fe989ee7e7476bc9af24f2cfac7cebb4693a9598	2027-01-03 21:24:46.421	\N	2026-12-27 14:24:46.427032
13b5867d-31ac-4a15-83cd-c478d8b39b89	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	b72f93022f1251d180923165ec236244142aa3c22657286647f48410c2cee489	2027-01-03 21:36:43.939	\N	2026-12-27 14:36:43.944228
438955d3-d20c-4582-ad99-fbf950f65144	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	ed6c363ac401f5550834b5113a88db67b2294a0d2d391d3817914a26642270ec	2027-01-03 21:39:45.343	\N	2026-12-27 14:39:45.348595
3cccaf2b-6e7a-4f0d-b30b-c3068d7fd16e	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	4bfc9a4a94d2c22ad0a003e1f3ac34074cdcff4357f0aae4e005ca9c7d96de0c	2027-01-03 21:45:15.555	\N	2026-12-27 14:45:15.557574
e9da60d9-6835-4ea3-bcf4-07c6c1269975	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	18cbf1fccad9a95b6eafd53b2c6aef6e7cea907a9091bccd2840c1a7bb9088e0	2027-01-03 21:45:21.734	\N	2026-12-27 14:45:21.73657
c6f63352-7080-4ced-a0a3-ba0e3fbc0953	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	5d05bb5d5ab846f5b6542989b02624b2440da5d4e748fe1b8c24606da7dd876e	2027-01-03 22:33:49.444	\N	2026-12-27 15:33:49.44585
fb2095f0-8503-4b24-a501-9fe82ce6a34e	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	854e91dac435444d748d3c75a9e9267fbfff8d774bc6a6c2110a42bc3e193d0a	2027-01-03 22:47:20.786	\N	2026-12-27 15:47:20.789286
0bf74c18-49d1-456e-be03-a02045c57206	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	13f087b4b9ab89f6aed82341c4b66900335c201b667d424e361cc0200c19b6b1	2027-01-03 22:51:03.036	\N	2026-12-27 15:51:03.038319
c0e16528-caaa-4222-bfe4-9e25bcb0b0e6	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	ad334abe5e9f06d2b1048f96db2345758776d603714bc05999d82f708ed63cc5	2027-01-03 23:06:48.374	\N	2026-12-27 16:06:48.37863
e9a1acdd-5d55-4d40-bafc-45c329369f33	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	6cf77f6af1951d5cc3a7599a8bf7b38d0e752638ce44fe87ca281013f974cc29	2027-01-03 23:08:28.006	\N	2026-12-27 16:08:28.009074
2ca4de74-fd0d-415e-944f-07db7313d344	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	36e7f1c94540831fddc070de5980e7625d8dac54992edae6bfb7f5ed6a789e06	2027-01-03 23:11:52.731	\N	2026-12-27 16:11:52.734075
883e7ccb-ffdc-4aae-8cde-49e2e749d757	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	fb370934c73df8928d565b544f024351c91b26ff76a176d4b3a9a2ab58b50423	2027-01-03 23:13:57.596	\N	2026-12-27 16:13:57.598033
a2ebdfcb-b2dd-4f41-8a47-45259680eb33	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	1dae4ac65fe46ab548206f4a94a174561272743b13b5bacf33bc5f6db0297291	2027-01-03 23:14:59.347	\N	2026-12-27 16:14:59.349601
8ac02df1-0453-48e5-bb49-6e1d240491fe	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	35378e34f3aae066710602163cc9a962c78e5e13d3de09d3d81c15f1d1b4673e	2027-01-03 23:19:02.24	\N	2026-12-27 16:19:02.246239
f8d36836-18c1-4914-9236-5005015507fd	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	dc5b85f0ab3fa7c6130ff2ad7a95f9f0415ea0a1403102b319d13a0d67990e85	2027-01-03 23:21:48.205	\N	2026-12-27 16:21:48.206968
52687229-b702-4389-b8ee-62caaef566ae	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	fd2c3283cbc10f30304908716ec9956c31e60e36af322c340713fa6d1766ba33	2027-01-03 23:33:10.066	\N	2026-12-27 16:33:10.070285
355ec767-4c7e-446c-9914-2c8abff020d2	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	1fbfbfb2abd6c2520f7e8e0df20dffd84da0eb45fc47c56ef78be39d68756c8e	2027-01-03 23:33:45.71	\N	2026-12-27 16:33:45.715231
fc343069-5ab6-4219-8fe9-309ce53d2176	f28ae390-139f-436f-9912-89689e855fd8	7e974155956dee4c8ebc8ec6dd888d82e3617a35efb31e3c12effe2cd16c24f2	2027-01-04 21:58:50.281	\N	2026-12-28 14:58:50.287806
dcfaa5d3-bf7b-463d-99fd-c9dcdbf8bf68	f28ae390-139f-436f-9912-89689e855fd8	d35a45efc8ced63b8d6c99a5fc14f09e4bde2cb459f618bdab6403bd7628f6ec	2027-01-04 22:35:12.162	\N	2026-12-28 15:35:12.17135
dcea48cd-69c8-4e04-96f5-26c0fdc6777b	f28ae390-139f-436f-9912-89689e855fd8	c60be5695cde711c71df5d1992975b426dd4588cb7b2870474c3753f48bdd309	2027-01-04 22:48:21.129	\N	2026-12-28 15:48:21.130618
8760d5a1-381a-44bc-8c8a-39be329f844b	f28ae390-139f-436f-9912-89689e855fd8	935a6dca2a9c60a81ee670effcec1eec8f4d42ba4d66b7bcca427e4e8325b0be	2027-01-04 23:01:25.436	\N	2026-12-28 16:01:25.438682
0a307632-fa22-4f21-bd1f-5954e72914c6	f28ae390-139f-436f-9912-89689e855fd8	52de68e7af7b74b54f60517bc7ba09db209dad0aba84b7fd46b241706f3c10c5	2027-01-04 23:05:02.588	\N	2026-12-28 16:05:02.592582
2b701956-2c7c-49b6-929d-d71af6fd2850	f28ae390-139f-436f-9912-89689e855fd8	650d4a6381c309982facb8a2f29044d1329827b58b48a489a810b33bee494b4f	2027-01-04 23:08:29.253	\N	2026-12-28 16:08:29.25611
256809b7-1856-4eb6-be98-64778e4e14db	f28ae390-139f-436f-9912-89689e855fd8	582aa029c25ec604dc45e4fcb2687633d9a6696614d4de8ec9834e4f007fa18c	2027-01-04 23:20:13.091	\N	2026-12-28 16:20:13.098443
920f8c49-27a0-4985-9e72-070e9058a492	f28ae390-139f-436f-9912-89689e855fd8	33ec75949bc8a6a67fed10d723bf70132bc761d42c8594fedab82d491cba5e86	2027-01-06 18:14:47.272	\N	2026-12-30 11:14:47.27922
3f50c2eb-fd67-4c9f-a4be-bbe679a275ef	530fb5a0-e4c5-46fc-8f75-d279568ea74e	46d753e8053b4708b4e64b01d174f068def92b15b15319b93cc89311b1ae31cc	2027-01-06 19:54:07.167	\N	2026-12-30 12:54:07.169842
d85494b7-e934-41e2-b60e-27b8730a4370	530fb5a0-e4c5-46fc-8f75-d279568ea74e	598384e607d114753e26899c091bd6c08eeb3979532c024b147a761732008125	2027-01-06 20:02:19.264	\N	2026-12-30 13:02:19.266156
569ac9df-4d64-44c5-98bf-838aa994b530	530fb5a0-e4c5-46fc-8f75-d279568ea74e	4582f2d139aa542f40a3c803ee360c8db1c77aa32185ee76da24cb5faea15178	2027-01-06 20:06:36.899	\N	2026-12-30 13:06:36.902895
\.


--
-- Data for Name: rekomendasi_kb; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.rekomendasi_kb (id, tanggal_mulai, interval_hari, jam_pengingat, deskripsi, catatan_bidan, status, created_at, kb_id, pasien_id, bidan_id) FROM stdin;
1	2026-12-27	1	20:00	bagus	rentan	Diberikan	2026-12-27 13:22:29.028131	3	f28ae390-139f-436f-9912-89689e855fd8	806eec9a-5a01-45e0-9e3f-e5080429edbb
\.


--
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.role_permissions (role_id, permission_id) FROM stdin;
a4ba8ec4-14fb-46fa-9463-42e077c5bfe3	c3aa2d09-9fd0-4555-b867-a71888527683
a4ba8ec4-14fb-46fa-9463-42e077c5bfe3	82b60b04-547e-4337-84c6-72ae55901743
be4d1e85-1747-4982-8fbd-67803314a14b	c3aa2d09-9fd0-4555-b867-a71888527683
a4ba8ec4-14fb-46fa-9463-42e077c5bfe3	24eb2bbe-4b35-4b2e-811a-8b875a1f4267
f231b97f-3491-42a9-b515-111afb7c6044	85046342-9a07-437b-b880-27627f98e6f4
f231b97f-3491-42a9-b515-111afb7c6044	d0af0991-1c4d-433d-9a63-0556ea065662
f231b97f-3491-42a9-b515-111afb7c6044	7ef1b3d7-0e32-414f-86ac-0dfc7d02c1e1
f231b97f-3491-42a9-b515-111afb7c6044	cdb2bd6b-0679-4aee-9570-9ff6da8941dd
f231b97f-3491-42a9-b515-111afb7c6044	534fafbb-1bc6-4239-a38b-b153ad1eaf16
f231b97f-3491-42a9-b515-111afb7c6044	dd09a1c8-31a5-41fd-a18c-37dc8b74835a
f231b97f-3491-42a9-b515-111afb7c6044	b3a9fbb5-6808-488b-b0f5-502d4e78cb2c
f231b97f-3491-42a9-b515-111afb7c6044	6a86210f-dd8a-4243-845e-7d9b026244af
f231b97f-3491-42a9-b515-111afb7c6044	c3aa2d09-9fd0-4555-b867-a71888527683
a4ba8ec4-14fb-46fa-9463-42e077c5bfe3	750f2691-1564-45ae-a6c8-72cb67d99793
a4ba8ec4-14fb-46fa-9463-42e077c5bfe3	fd00bad9-e8de-487a-85f9-649035b50ad9
a4ba8ec4-14fb-46fa-9463-42e077c5bfe3	d213e64f-07cf-445c-bf83-b9f9464db4f3
a4ba8ec4-14fb-46fa-9463-42e077c5bfe3	46d046d8-b3c8-495f-b4a1-c496b7b152b6
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (id, name, description, "isActive", created_at, updated_at, deleted_at) FROM stdin;
a4ba8ec4-14fb-46fa-9463-42e077c5bfe3	admin	Administrator	t	2026-12-19 09:59:13.197862	2026-12-19 09:59:13.197862	\N
f231b97f-3491-42a9-b515-111afb7c6044	bidan	Bidan	t	2026-12-19 09:59:13.197862	2026-12-19 09:59:13.197862	\N
be4d1e85-1747-4982-8fbd-67803314a14b	user	User	t	2026-12-19 09:59:13.197862	2026-12-19 09:59:13.197862	\N
\.


--
-- Data for Name: screenings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.screenings (id, jenis, label, skor, skor_maks, tingkat_risiko, created_at, user_id) FROM stdin;
1	pcos	Berpotensi PCOS	8	11	tinggi	2026-12-27 17:34:43.632465	f28ae390-139f-436f-9912-89689e855fd8
\.


--
-- Data for Name: story; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.story (id, user_id, category_id, foto, created_at, updated_at, deleted_at, judul, konten, is_anonim, jumlah_suka, jumlah_simpan) FROM stdin;
c9a1ad69-5a66-4a2c-87bd-3faf70a172d3	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	1	\N	2026-12-27 14:30:55.550716	2026-12-27 14:30:55.550716	\N	pcos	sembuh	f	0	0
cf5fd5d9-05e0-46d3-9e51-3ad9bd0c0de8	dc98fac0-b5fe-4051-b72c-d74ed00e0f92	1	\N	2026-12-27 14:31:13.521087	2026-12-27 14:40:34.418927	2026-12-27 14:40:34.418927	promil	sukses	t	0	0
\.


--
-- Data for Name: transactions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.transactions (id, user_id, mode_id, tanggal_transaksi, tanggal_terakhir, created_at, updated_at, lama_siklus, durasi_menstruasi) FROM stdin;
\.


--
-- Data for Name: user_roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_roles (user_id, role_id) FROM stdin;
dc98fac0-b5fe-4051-b72c-d74ed00e0f92	a4ba8ec4-14fb-46fa-9463-42e077c5bfe3
ae326ab8-c8fc-474c-8236-79fd28b007cd	a4ba8ec4-14fb-46fa-9463-42e077c5bfe3
f28ae390-139f-436f-9912-89689e855fd8	be4d1e85-1747-4982-8fbd-67803314a14b
806eec9a-5a01-45e0-9e3f-e5080429edbb	f231b97f-3491-42a9-b515-111afb7c6044
74c1f195-1a6e-4f29-adf2-21bc0596e1b9	f231b97f-3491-42a9-b515-111afb7c6044
742b00b0-e4eb-4951-9c26-5f627d09850b	be4d1e85-1747-4982-8fbd-67803314a14b
01eca2a7-ecb4-466e-ab5a-349cc9ddbb2f	be4d1e85-1747-4982-8fbd-67803314a14b
530fb5a0-e4c5-46fc-8f75-d279568ea74e	be4d1e85-1747-4982-8fbd-67803314a14b
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, nama, email, password, created_at, updated_at, deleted_at, is_active, google_sub, tanggal_haid_terakhir, phase_id, tanggal_lahir, bidan_id, is_verified, no_str, lokasi_praktik, no_telepon, mode_aktif, panjang_siklus, durasi_haid, pola_siklus, mode_id) FROM stdin;
ae326ab8-c8fc-474c-8236-79fd28b007cd	Admin	admin@ovulla.com	$2b$10$mUbyhaFMcpPKLWo326mRmePRfzg4lHaRwye.0gf.z2oz2PgtdeGcW	2026-12-10 02:35:23.947589	2026-12-10 02:35:23.947589	\N	t	\N	\N	\N	\N	\N	f	\N	\N	\N	menstruasi	28	5	Teratur	\N
92ae10c2-6fae-499d-8d09-15c2b1122430	tini	tini@gmail.com	$2b$10$PpQKDSiAdVZWAE6XJKWGY.zFNUD.2IrJ.l764e/XF6eoLTTqRwdsS	2026-12-16 13:56:32.534785	2026-12-16 13:56:32.534785	\N	t	\N	\N	\N	\N	\N	f	\N	\N	\N	menstruasi	28	5	Teratur	\N
04dd5d03-88b1-4660-b725-f6609a3904f4	nela	nela@gmail.com	$2b$10$r344bFkWvm6Fy3ZpRZLFR.aAqIEVacFRzZhLQ8h5xpOPdSh/HU/Cm	2026-12-17 04:45:55.369955	2026-12-17 04:45:55.369955	\N	t	\N	\N	\N	\N	\N	f	\N	\N	\N	menstruasi	28	5	Teratur	\N
dc98fac0-b5fe-4051-b72c-d74ed00e0f92	admin	admin@gmail.com	$2b$10$hOSjsM0H6yISbZho.JY.fuVHCckdOiIBAEAklFZ2ovCE86J4SyzI.	2026-12-19 02:32:11.929219	2026-12-19 02:32:11.929219	\N	t	\N	\N	\N	\N	\N	f	\N	\N	\N	menstruasi	28	5	Teratur	\N
806eec9a-5a01-45e0-9e3f-e5080429edbb	vaena	vaena@gmail.com	$2b$10$8d2/pLedcZG0XVXqBBEjmuZS0JOZtJih2DfmMnGjNgibQ73qhJLfG	2026-12-16 11:16:33.96616	2026-12-27 12:11:04.974269	\N	t	\N	\N	\N	\N	\N	t	123456789	Klinik Sehat Tegal ceria	\N	menstruasi	28	5	Teratur	\N
74c1f195-1a6e-4f29-adf2-21bc0596e1b9	Nisa S.Tr.Keb	nisa@gmail.com	$2b$10$idScHjn/l9ZoLjL35kjx2.8ErtIvHFKcfSizmbXjRsvFkq1w20WZG	2026-12-27 12:25:16.096359	2026-12-27 12:32:10.050502	2026-12-27 12:32:10.050502	t	\N	\N	\N	\N	\N	t	2345678	Slawi	\N	menstruasi	28	5	Teratur	\N
f28ae390-139f-436f-9912-89689e855fd8	nares	nares@gmail.com	$2b$10$r3umfeiJ0n8kHjLD7G4BU.NtM15Un.uft2OgxrpvB2dmQ3gsLEVF2	2026-12-16 22:05:26.250125	2026-12-27 13:33:42.302102	\N	t	\N	\N	\N	\N	806eec9a-5a01-45e0-9e3f-e5080429edbb	f	\N	\N	081234567889	menstruasi	28	5	Teratur	\N
742b00b0-e4eb-4951-9c26-5f627d09850b	lola	lola@gmail.com	$2b$10$pEIqC/dpO5Dl..PHbCY2.eskACO.r0GPxFpZ03yEQFlx2f/bZ4D7W	2026-12-27 13:34:12.262173	2026-12-27 13:34:23.718331	2026-12-27 13:34:23.718331	t	\N	\N	\N	\N	\N	f	\N	\N		menstruasi	28	5	Teratur	\N
01eca2a7-ecb4-466e-ab5a-349cc9ddbb2f	Vaena miftakhur	miftakhur@gmail.com	$2b$10$gGqjFiTCB2ul8bazx0EX5uQHWmAKCN9FQSz2.zR3qpSG7eiFkh43S	2026-12-28 15:08:27.737727	2026-12-28 15:08:27.737727	\N	t	\N	\N	\N	\N	\N	f	\N	\N	\N	menstruasi	28	5	Teratur	\N
530fb5a0-e4c5-46fc-8f75-d279568ea74e	Isti	isti020592@gmail.com	\N	2026-12-30 12:54:07.086447	2026-12-30 12:54:07.086447	\N	t	113394504529766788031	\N	\N	\N	\N	f	\N	\N	\N	menstruasi	28	5	Teratur	\N
\.


--
-- Data for Name: users_kb; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users_kb (kb_id, user_id) FROM stdin;
2	f28ae390-139f-436f-9912-89689e855fd8
\.


--
-- Name: catatan_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.catatan_id_seq', 2, true);


--
-- Name: category_story_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.category_story_id_seq', 5, true);


--
-- Name: detail_transaksi_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.detail_transaksi_id_seq', 1, false);


--
-- Name: kb_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.kb_id_seq', 3, true);


--
-- Name: konsultasi_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.konsultasi_id_seq', 1, true);


--
-- Name: modes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.modes_id_seq', 4, true);


--
-- Name: phase_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.phase_id_seq', 5, true);


--
-- Name: questions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.questions_id_seq', 6, true);


--
-- Name: recommendation_transactions_detail_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.recommendation_transactions_detail_id_seq', 1, false);


--
-- Name: rekomendasi_kb_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.rekomendasi_kb_id_seq', 1, true);


--
-- Name: screenings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.screenings_id_seq', 1, true);


--
-- Name: questions PK_08a6d4b0f49ff300bf3a0ca60ac; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.questions
    ADD CONSTRAINT "PK_08a6d4b0f49ff300bf3a0ca60ac" PRIMARY KEY (id);


--
-- Name: recommendation_transactions_detail PK_238a6c3c48da513cc6b758e5583; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recommendation_transactions_detail
    ADD CONSTRAINT "PK_238a6c3c48da513cc6b758e5583" PRIMARY KEY (id);


--
-- Name: user_roles PK_23ed6f04fe43066df08379fd034; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT "PK_23ed6f04fe43066df08379fd034" PRIMARY KEY (user_id, role_id);


--
-- Name: role_permissions PK_25d24010f53bb80b78e412c9656; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT "PK_25d24010f53bb80b78e412c9656" PRIMARY KEY (role_id, permission_id);


--
-- Name: story PK_28fce6873d61e2cace70a0f3361; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.story
    ADD CONSTRAINT "PK_28fce6873d61e2cace70a0f3361" PRIMARY KEY (id);


--
-- Name: screenings PK_343138765d7d5a69f71b2ff7795; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.screenings
    ADD CONSTRAINT "PK_343138765d7d5a69f71b2ff7795" PRIMARY KEY (id);


--
-- Name: ml_inference_models PK_3816ea0132c016b79ae3a5d5208; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ml_inference_models
    ADD CONSTRAINT "PK_3816ea0132c016b79ae3a5d5208" PRIMARY KEY (id);


--
-- Name: modes PK_446efd5bcafbf52cb81f51d425a; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.modes
    ADD CONSTRAINT "PK_446efd5bcafbf52cb81f51d425a" PRIMARY KEY (id);


--
-- Name: kb PK_4795ea5c5afa31c7aed79f6896f; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kb
    ADD CONSTRAINT "PK_4795ea5c5afa31c7aed79f6896f" PRIMARY KEY (id);


--
-- Name: users_kb PK_574683a61dbe7b8c7507b4c81b5; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users_kb
    ADD CONSTRAINT "PK_574683a61dbe7b8c7507b4c81b5" PRIMARY KEY (kb_id, user_id);


--
-- Name: detail_transaksi PK_7bc69dab6c347500167bc63e48c; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detail_transaksi
    ADD CONSTRAINT "PK_7bc69dab6c347500167bc63e48c" PRIMARY KEY (id);


--
-- Name: refresh_tokens PK_7d8bee0204106019488c4c50ffa; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT "PK_7d8bee0204106019488c4c50ffa" PRIMARY KEY (id);


--
-- Name: permissions PK_920331560282b8bd21bb02290df; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT "PK_920331560282b8bd21bb02290df" PRIMARY KEY (id);


--
-- Name: transactions PK_a219afd8dd77ed80f5a862f1db9; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT "PK_a219afd8dd77ed80f5a862f1db9" PRIMARY KEY (id);


--
-- Name: users PK_a3ffb1c0c8416b9fc6f907b7433; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "PK_a3ffb1c0c8416b9fc6f907b7433" PRIMARY KEY (id);


--
-- Name: phase PK_a9cac5076fb19818ed0f871bea8; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phase
    ADD CONSTRAINT "PK_a9cac5076fb19818ed0f871bea8" PRIMARY KEY (id);


--
-- Name: catatan PK_b245e854e79c6852a948a0ecfc5; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.catatan
    ADD CONSTRAINT "PK_b245e854e79c6852a948a0ecfc5" PRIMARY KEY (id);


--
-- Name: rekomendasi_kb PK_b90bbdec34f1ecf00be4acd373b; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rekomendasi_kb
    ADD CONSTRAINT "PK_b90bbdec34f1ecf00be4acd373b" PRIMARY KEY (id);


--
-- Name: artikel PK_bba1367c30e25eaba3e75f92b36; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.artikel
    ADD CONSTRAINT "PK_bba1367c30e25eaba3e75f92b36" PRIMARY KEY (id);


--
-- Name: roles PK_c1433d71a4838793a49dcad46ab; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT "PK_c1433d71a4838793a49dcad46ab" PRIMARY KEY (id);


--
-- Name: konsultasi PK_ea9b0520ad47d94af9021f41063; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.konsultasi
    ADD CONSTRAINT "PK_ea9b0520ad47d94af9021f41063" PRIMARY KEY (id);


--
-- Name: category_story PK_fc87cfab894bf722a256298ac19; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.category_story
    ADD CONSTRAINT "PK_fc87cfab894bf722a256298ac19" PRIMARY KEY (id);


--
-- Name: category_story UQ_41df64fc4251c9ab0f3d953e330; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.category_story
    ADD CONSTRAINT "UQ_41df64fc4251c9ab0f3d953e330" UNIQUE (category_name);


--
-- Name: permissions UQ_48ce552495d14eae9b187bb6716; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT "UQ_48ce552495d14eae9b187bb6716" UNIQUE (name);


--
-- Name: roles UQ_648e3f5447f725579d7d4ffdfb7; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT "UQ_648e3f5447f725579d7d4ffdfb7" UNIQUE (name);


--
-- Name: users UQ_68b61ba0fb359b93b517cf1073d; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "UQ_68b61ba0fb359b93b517cf1073d" UNIQUE (google_sub);


--
-- Name: users UQ_97672ac88f789774dd47f7c8be3; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "UQ_97672ac88f789774dd47f7c8be3" UNIQUE (email);


--
-- Name: modes UQ_d6b70aea48bc61d29962b2b1309; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.modes
    ADD CONSTRAINT "UQ_d6b70aea48bc61d29962b2b1309" UNIQUE (jenis);


--
-- Name: IDX_2e0d5c5b934e1ef06b6e88f5fd; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_2e0d5c5b934e1ef06b6e88f5fd" ON public.users_kb USING btree (kb_id);


--
-- Name: IDX_671960774183778cb726536806; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_671960774183778cb726536806" ON public.ml_inference_models USING btree (model_key, is_active);


--
-- Name: IDX_7d0235ed487ba3b8c1dcc93634; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_7d0235ed487ba3b8c1dcc93634" ON public.artikel USING btree (mode_kode);


--
-- Name: IDX_88e434b22f1a9e2bb7df45771c; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_88e434b22f1a9e2bb7df45771c" ON public.users_kb USING btree (user_id);


--
-- Name: IDX_c685d02fcd695262a5e6b8b27e; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_c685d02fcd695262a5e6b8b27e" ON public.ml_inference_models USING btree (model_key);


--
-- Name: transactions FK_035e6dff84d8a3df6c3328cf147; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT "FK_035e6dff84d8a3df6c3328cf147" FOREIGN KEY (mode_id) REFERENCES public.modes(id);


--
-- Name: users FK_144a0bc57f50a95abf0e17989ee; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "FK_144a0bc57f50a95abf0e17989ee" FOREIGN KEY (bidan_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: role_permissions FK_17022daf3f885f7d35423e9971e; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT "FK_17022daf3f885f7d35423e9971e" FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- Name: role_permissions FK_178199805b901ccd220ab7740ec; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT "FK_178199805b901ccd220ab7740ec" FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: rekomendasi_kb FK_18b172da3c3e0d8e7e63052cdcb; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rekomendasi_kb
    ADD CONSTRAINT "FK_18b172da3c3e0d8e7e63052cdcb" FOREIGN KEY (bidan_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: users_kb FK_2e0d5c5b934e1ef06b6e88f5fde; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users_kb
    ADD CONSTRAINT "FK_2e0d5c5b934e1ef06b6e88f5fde" FOREIGN KEY (kb_id) REFERENCES public.kb(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: refresh_tokens FK_3ddc983c5f7bcf132fd8732c3f4; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT "FK_3ddc983c5f7bcf132fd8732c3f4" FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: users FK_503ce7a7c8eb3a9b82e13b81de6; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "FK_503ce7a7c8eb3a9b82e13b81de6" FOREIGN KEY (mode_id) REFERENCES public.modes(id) ON DELETE SET NULL;


--
-- Name: konsultasi FK_562c4122752abdce2c37d88e827; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.konsultasi
    ADD CONSTRAINT "FK_562c4122752abdce2c37d88e827" FOREIGN KEY (pasien_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: story FK_589357d02407f12acd53c87d53f; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.story
    ADD CONSTRAINT "FK_589357d02407f12acd53c87d53f" FOREIGN KEY (category_id) REFERENCES public.category_story(id);


--
-- Name: screenings FK_5ad7a65320c3c6484b9c205c1ea; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.screenings
    ADD CONSTRAINT "FK_5ad7a65320c3c6484b9c205c1ea" FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: kb FK_62c39c9bf267f3f4db4eb62cfcb; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kb
    ADD CONSTRAINT "FK_62c39c9bf267f3f4db4eb62cfcb" FOREIGN KEY (created_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: detail_transaksi FK_75c9ea9f79e9ee02c0ece0899e8; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detail_transaksi
    ADD CONSTRAINT "FK_75c9ea9f79e9ee02c0ece0899e8" FOREIGN KEY (pertanyaan_id) REFERENCES public.questions(id);


--
-- Name: users FK_8733a0b426949685fdfbece2545; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "FK_8733a0b426949685fdfbece2545" FOREIGN KEY (phase_id) REFERENCES public.phase(id) ON DELETE SET NULL;


--
-- Name: user_roles FK_87b8888186ca9769c960e926870; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT "FK_87b8888186ca9769c960e926870" FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: users_kb FK_88e434b22f1a9e2bb7df45771c0; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users_kb
    ADD CONSTRAINT "FK_88e434b22f1a9e2bb7df45771c0" FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: catatan FK_8cde9569508a0f18f397f05350b; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.catatan
    ADD CONSTRAINT "FK_8cde9569508a0f18f397f05350b" FOREIGN KEY (pasien_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: recommendation_transactions_detail FK_ac592a99e7f3d07ee6a30aa64f2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recommendation_transactions_detail
    ADD CONSTRAINT "FK_ac592a99e7f3d07ee6a30aa64f2" FOREIGN KEY (transaksi_id) REFERENCES public.transactions(id) ON DELETE CASCADE;


--
-- Name: user_roles FK_b23c65e50a758245a33ee35fda1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT "FK_b23c65e50a758245a33ee35fda1" FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: story FK_cac14a7871997a849f8fc2dd20c; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.story
    ADD CONSTRAINT "FK_cac14a7871997a849f8fc2dd20c" FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: transactions FK_e9acc6efa76de013e8c1553ed2b; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT "FK_e9acc6efa76de013e8c1553ed2b" FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: rekomendasi_kb FK_ea9491ef730dc88c964fbc253fa; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rekomendasi_kb
    ADD CONSTRAINT "FK_ea9491ef730dc88c964fbc253fa" FOREIGN KEY (kb_id) REFERENCES public.kb(id) ON DELETE CASCADE;


--
-- Name: catatan FK_ecaaae35eeb9ccc3fbc301a7668; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.catatan
    ADD CONSTRAINT "FK_ecaaae35eeb9ccc3fbc301a7668" FOREIGN KEY (bidan_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: rekomendasi_kb FK_ed79b079a948a2b0cc4017e4fdf; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rekomendasi_kb
    ADD CONSTRAINT "FK_ed79b079a948a2b0cc4017e4fdf" FOREIGN KEY (pasien_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: konsultasi FK_ed8562f36aa3e5717959142d4c1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.konsultasi
    ADD CONSTRAINT "FK_ed8562f36aa3e5717959142d4c1" FOREIGN KEY (bidan_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: detail_transaksi FK_f95375947400d3da46d01a4cddf; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detail_transaksi
    ADD CONSTRAINT "FK_f95375947400d3da46d01a4cddf" FOREIGN KEY (transaksi_id) REFERENCES public.transactions(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict Eqm3W3siDK9rYMniKW8E82DhDYwIIYm7WTkjZ2Kg6XKKPITW7kxjqscdBVebFch

