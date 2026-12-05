--
-- PostgreSQL database dump
--

\restrict MfPJwNmE8SVq6Bd3yNIfoIq7y1NMTXidJ58d3rSBOry2YKz1C6RLX91S7rwI6qN

-- Dumped from database version 18.0
-- Dumped by pg_dump version 18.0

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: knowledge_base; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA knowledge_base;


--
-- Name: zhiyan; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA zhiyan;


--
-- Name: set_updated_at(); Type: FUNCTION; Schema: zhiyan; Owner: -
--

CREATE FUNCTION zhiyan.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: agent_jobs; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.agent_jobs (
    job_id text NOT NULL,
    agent_type text NOT NULL,
    paper_ids text DEFAULT '[]'::text NOT NULL,
    extra_params text DEFAULT '{}'::text NOT NULL,
    status text NOT NULL,
    result text,
    created_at text NOT NULL,
    updated_at text NOT NULL
);


--
-- Name: audit_logs; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.audit_logs (
    log_id integer NOT NULL,
    operate_time text NOT NULL,
    operate_user_id text,
    operate_name text,
    user_ip text,
    operate_type text NOT NULL,
    operate_sub_type text NOT NULL,
    target_resource_type text,
    target_resource_id text,
    resource_title text,
    operate_content text DEFAULT '{}'::text NOT NULL,
    is_system_op boolean DEFAULT false NOT NULL
);


--
-- Name: audit_logs_log_id_seq; Type: SEQUENCE; Schema: knowledge_base; Owner: -
--

CREATE SEQUENCE knowledge_base.audit_logs_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: audit_logs_log_id_seq; Type: SEQUENCE OWNED BY; Schema: knowledge_base; Owner: -
--

ALTER SEQUENCE knowledge_base.audit_logs_log_id_seq OWNED BY knowledge_base.audit_logs.log_id;


--
-- Name: collection_papers; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.collection_papers (
    collection_id integer NOT NULL,
    paper_id text NOT NULL,
    note text,
    added_at text NOT NULL
);


--
-- Name: crawler_task_runs; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.crawler_task_runs (
    id integer NOT NULL,
    task_name text NOT NULL,
    task_start_time text NOT NULL,
    task_end_time text NOT NULL,
    add_paper_count integer DEFAULT 0 NOT NULL,
    skip_paper_count integer DEFAULT 0 NOT NULL,
    exception_create_time text,
    crawl_exit_code integer,
    import_exit_code integer,
    log_file text,
    summary text DEFAULT '{}'::text NOT NULL,
    created_at text NOT NULL
);


--
-- Name: crawler_task_runs_id_seq; Type: SEQUENCE; Schema: knowledge_base; Owner: -
--

CREATE SEQUENCE knowledge_base.crawler_task_runs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: crawler_task_runs_id_seq; Type: SEQUENCE OWNED BY; Schema: knowledge_base; Owner: -
--

ALTER SEQUENCE knowledge_base.crawler_task_runs_id_seq OWNED BY knowledge_base.crawler_task_runs.id;


--
-- Name: dpo_generation_runs; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.dpo_generation_runs (
    run_id text NOT NULL,
    user_id text,
    status text NOT NULL,
    generator_version text NOT NULL,
    chunk_ids text DEFAULT '[]'::text NOT NULL,
    dpo_count integer DEFAULT 0 NOT NULL,
    blocked_count integer DEFAULT 0 NOT NULL,
    missing_count integer DEFAULT 0 NOT NULL,
    blocked_chunk_ids text DEFAULT '[]'::text NOT NULL,
    missing_chunk_ids text DEFAULT '[]'::text NOT NULL,
    created_at text NOT NULL,
    updated_at text NOT NULL
);


--
-- Name: dpo_pairs; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.dpo_pairs (
    dpo_pair_id text NOT NULL,
    run_id text NOT NULL,
    candidate_id text NOT NULL,
    chunk_id text NOT NULL,
    paper_id text,
    paper_title text,
    prompt text NOT NULL,
    chosen text NOT NULL,
    rejected text NOT NULL,
    generator_version text NOT NULL,
    created_at text NOT NULL,
    updated_at text NOT NULL
);


--
-- Name: paper_chunks; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.paper_chunks (
    chunk_id text NOT NULL,
    paper_id text NOT NULL,
    chunk_index integer NOT NULL,
    content text NOT NULL,
    page_no integer,
    vector_key text,
    section_path text,
    parent_chunk_id text,
    splitter text,
    cut_method text,
    chunk_create_time text,
    chunk_update_time text,
    chunk_expire_time text,
    created_at text NOT NULL
);


--
-- Name: paper_fulltexts; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.paper_fulltexts (
    paper_id text NOT NULL,
    minio_pdf_key text,
    extraction_method text DEFAULT 'fallback_decode'::text NOT NULL,
    clean_strategy text DEFAULT 'body_sections_v1'::text NOT NULL,
    raw_text text,
    clean_text text,
    raw_chars integer DEFAULT 0 NOT NULL,
    clean_chars integer DEFAULT 0 NOT NULL,
    mojibake_hits integer DEFAULT 0 NOT NULL,
    parse_finish_time text NOT NULL,
    upload_time text NOT NULL,
    update_time text NOT NULL
);


--
-- Name: papers; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.papers (
    id text NOT NULL,
    publish_venue text,
    title text NOT NULL,
    publish_year integer,
    abstract text,
    keywords text DEFAULT '[]'::text NOT NULL,
    pdf_url text,
    arxiv_url text,
    github_url text,
    project_url text,
    source_url text,
    arxiv_id text,
    citations integer,
    related_papers text DEFAULT '[]'::text NOT NULL,
    tasks text DEFAULT '[]'::text NOT NULL,
    methods text DEFAULT '[]'::text NOT NULL,
    research_area text,
    subfield text,
    task_name text,
    paper_url text,
    source_page text,
    citation_count integer DEFAULT 0,
    author text DEFAULT '[]'::text NOT NULL,
    minio_pdf_key text,
    parse_status integer DEFAULT 1,
    parse_error text,
    upload_time text,
    parse_finish_time text,
    chunk_gen_time text,
    vector_index_time text,
    last_refresh_time text,
    update_time text,
    last_access_time text,
    delete_time text,
    metadata_updated_at text,
    source_file text,
    raw_metadata text,
    source text DEFAULT 'crawler'::text,
    created_at text NOT NULL,
    updated_at text NOT NULL
);


--
-- Name: qa_candidates; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.qa_candidates (
    candidate_id text NOT NULL,
    run_id text NOT NULL,
    chunk_id text NOT NULL,
    paper_id text,
    paper_short_name text,
    paper_title text,
    chunk_index integer,
    section text,
    page integer,
    content_type text,
    question text NOT NULL,
    answer text NOT NULL,
    evidence_quote text NOT NULL,
    qa_type text,
    generator_model text,
    review_submitted boolean DEFAULT false NOT NULL,
    review_session_id text,
    created_at text NOT NULL,
    updated_at text NOT NULL
);


--
-- Name: qa_generation_runs; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.qa_generation_runs (
    run_id text NOT NULL,
    user_id text,
    status text NOT NULL,
    model text,
    batch_config text DEFAULT '{}'::text NOT NULL,
    chunk_ids text DEFAULT '[]'::text NOT NULL,
    qa_count integer DEFAULT 0 NOT NULL,
    error_count integer DEFAULT 0 NOT NULL,
    missing_count integer DEFAULT 0 NOT NULL,
    errors text DEFAULT '[]'::text NOT NULL,
    missing_chunk_ids text DEFAULT '[]'::text NOT NULL,
    created_at text NOT NULL,
    updated_at text NOT NULL
);


--
-- Name: qa_review_items; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.qa_review_items (
    review_item_id text NOT NULL,
    review_session_id text NOT NULL,
    candidate_id text,
    chunk_id text,
    paper_id text,
    paper_short_name text,
    question text NOT NULL,
    answer text NOT NULL,
    evidence_quote text NOT NULL,
    current_decision text DEFAULT 'PENDING'::text NOT NULL,
    decision_source text,
    reviewer text,
    automatic_triage_policy_version text,
    automatic_routing_reasons text DEFAULT '[]'::text NOT NULL,
    review_comment text,
    reviewed boolean DEFAULT false NOT NULL,
    reviewed_at text,
    created_at text NOT NULL,
    updated_at text NOT NULL
);


--
-- Name: qa_review_sessions; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.qa_review_sessions (
    review_session_id text NOT NULL,
    source_run_id text,
    user_id text,
    status text NOT NULL,
    total_count integer DEFAULT 0 NOT NULL,
    pending_count integer DEFAULT 0 NOT NULL,
    decided_count integer DEFAULT 0 NOT NULL,
    created_at text NOT NULL,
    updated_at text NOT NULL,
    closed_at text
);


--
-- Name: search_index; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.search_index (
    paper_id text NOT NULL,
    searchable_text text NOT NULL,
    updated_at text NOT NULL
);


--
-- Name: service_accounts; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.service_accounts (
    id integer NOT NULL,
    username text NOT NULL,
    role text DEFAULT '普通用户'::text NOT NULL,
    api_key text NOT NULL,
    call_count integer DEFAULT 0 NOT NULL,
    active boolean DEFAULT true NOT NULL,
    created_at text NOT NULL,
    updated_at text NOT NULL
);


--
-- Name: service_accounts_id_seq; Type: SEQUENCE; Schema: knowledge_base; Owner: -
--

CREATE SEQUENCE knowledge_base.service_accounts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: service_accounts_id_seq; Type: SEQUENCE OWNED BY; Schema: knowledge_base; Owner: -
--

ALTER SEQUENCE knowledge_base.service_accounts_id_seq OWNED BY knowledge_base.service_accounts.id;


--
-- Name: upload_tasks; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.upload_tasks (
    task_id text NOT NULL,
    user_id text NOT NULL,
    status text NOT NULL,
    temp_key text,
    title text,
    authors text DEFAULT '[]'::text NOT NULL,
    paper_id text,
    error text,
    created_at text NOT NULL,
    updated_at text NOT NULL
);


--
-- Name: user_collections; Type: TABLE; Schema: knowledge_base; Owner: -
--

CREATE TABLE knowledge_base.user_collections (
    id integer NOT NULL,
    user_id text NOT NULL,
    collection_name text NOT NULL,
    created_at text NOT NULL
);


--
-- Name: user_collections_id_seq; Type: SEQUENCE; Schema: knowledge_base; Owner: -
--

CREATE SEQUENCE knowledge_base.user_collections_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_collections_id_seq; Type: SEQUENCE OWNED BY; Schema: knowledge_base; Owner: -
--

ALTER SEQUENCE knowledge_base.user_collections_id_seq OWNED BY knowledge_base.user_collections.id;


--
-- Name: academic_figure_runs; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.academic_figure_runs (
    task_id uuid NOT NULL,
    user_id uuid NOT NULL,
    status character varying(40) NOT NULL,
    planning_mode character varying(20) NOT NULL,
    figure_type character varying(30) NOT NULL,
    input_files jsonb NOT NULL,
    options jsonb NOT NULL,
    figure_spec jsonb NOT NULL,
    dataset_summary jsonb NOT NULL,
    captions jsonb NOT NULL,
    quality_report jsonb NOT NULL,
    artifacts jsonb NOT NULL,
    warnings jsonb NOT NULL,
    completed_at timestamp with time zone,
    id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: agent_teams; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.agent_teams (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    owner_user_id uuid,
    name character varying(200) NOT NULL,
    description text,
    visibility character varying(16) DEFAULT 'PRIVATE'::character varying NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    team_config jsonb DEFAULT '{}'::jsonb NOT NULL,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT agent_teams_check CHECK (((((visibility)::text = 'PRIVATE'::text) AND (owner_user_id IS NOT NULL)) OR ((visibility)::text = 'PUBLIC'::text))),
    CONSTRAINT agent_teams_status_check CHECK (((status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('ACTIVE'::character varying)::text, ('DISABLED'::character varying)::text]))),
    CONSTRAINT agent_teams_version_check CHECK ((version > 0)),
    CONSTRAINT agent_teams_visibility_check CHECK (((visibility)::text = ANY (ARRAY[('PRIVATE'::character varying)::text, ('PUBLIC'::character varying)::text])))
);


--
-- Name: agents; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.agents (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code character varying(100) NOT NULL,
    name character varying(150) NOT NULL,
    category character varying(64) NOT NULL,
    description text,
    version integer DEFAULT 1 NOT NULL,
    config_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_by uuid,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT agents_status_check CHECK (((status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('ACTIVE'::character varying)::text, ('DISABLED'::character varying)::text]))),
    CONSTRAINT agents_version_check CHECK ((version > 0))
);


--
-- Name: artifacts; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.artifacts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    owner_user_id uuid NOT NULL,
    task_id uuid,
    parent_artifact_id uuid,
    version_no integer DEFAULT 1 NOT NULL,
    artifact_type character varying(32) NOT NULL,
    name character varying(500) NOT NULL,
    object_key text,
    content_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    status character varying(16) DEFAULT 'READY'::character varying NOT NULL,
    deleted_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT artifacts_status_check CHECK (((status)::text = ANY (ARRAY[('GENERATING'::character varying)::text, ('READY'::character varying)::text, ('FAILED'::character varying)::text, ('DELETED'::character varying)::text]))),
    CONSTRAINT artifacts_version_no_check CHECK ((version_no > 0))
);


--
-- Name: arxiv_daily_runs; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.arxiv_daily_runs (
    task_id uuid NOT NULL,
    user_id uuid NOT NULL,
    status character varying(40) NOT NULL,
    category character varying(20) NOT NULL,
    category_name character varying(100) NOT NULL,
    search_query character varying(200),
    refresh_requested boolean NOT NULL,
    source_url character varying(500) NOT NULL,
    paper_count smallint NOT NULL,
    categories jsonb NOT NULL,
    papers jsonb NOT NULL,
    warnings jsonb NOT NULL,
    fetched_at timestamp with time zone,
    completed_at timestamp with time zone,
    id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: audit_logs; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.audit_logs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    actor_user_id uuid,
    action character varying(150) NOT NULL,
    resource_type character varying(64),
    resource_id uuid,
    request_id character varying(100),
    ip_address inet,
    user_agent text,
    result character varying(16) NOT NULL,
    risk_level smallint DEFAULT 0 NOT NULL,
    detail_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT audit_logs_result_check CHECK (((result)::text = ANY (ARRAY[('SUCCESS'::character varying)::text, ('DENIED'::character varying)::text, ('FAILED'::character varying)::text]))),
    CONSTRAINT audit_logs_risk_level_check CHECK (((risk_level >= 0) AND (risk_level <= 3)))
);


--
-- Name: conversations; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.conversations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    title character varying(300),
    context_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    project_id uuid,
    CONSTRAINT conversations_status_check CHECK (((status)::text = ANY (ARRAY[('ACTIVE'::character varying)::text, ('ARCHIVED'::character varying)::text, ('DELETED'::character varying)::text])))
);


--
-- Name: document_versions; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.document_versions (
    document_id uuid NOT NULL,
    version_no integer NOT NULL,
    content text NOT NULL,
    content_json jsonb NOT NULL,
    source_task_id uuid,
    created_by uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    id uuid NOT NULL
);


--
-- Name: evaluations; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.evaluations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    target_type character varying(16) NOT NULL,
    target_id uuid,
    target_ref character varying(300),
    evaluator_type character varying(16) NOT NULL,
    metric_version character varying(64) NOT NULL,
    scores jsonb DEFAULT '{}'::jsonb NOT NULL,
    detail_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    passed boolean,
    evaluated_by uuid,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT evaluations_check CHECK (((target_id IS NOT NULL) OR (target_ref IS NOT NULL))),
    CONSTRAINT evaluations_evaluator_type_check CHECK (((evaluator_type)::text = ANY (ARRAY[('AUTO'::character varying)::text, ('LLM'::character varying)::text, ('HUMAN'::character varying)::text]))),
    CONSTRAINT evaluations_target_type_check CHECK (((target_type)::text = ANY (ARRAY[('AGENT'::character varying)::text, ('MODEL'::character varying)::text, ('TASK'::character varying)::text, ('SKILL'::character varying)::text, ('RAG'::character varying)::text])))
);


--
-- Name: exception_records; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.exception_records (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid,
    task_id uuid,
    source_type character varying(40) NOT NULL,
    severity character varying(16) NOT NULL,
    error_code character varying(100) NOT NULL,
    safe_message text NOT NULL,
    diagnostic_ref text,
    status character varying(16) DEFAULT 'OPEN'::character varying NOT NULL,
    handled_by uuid,
    resolution text,
    resolved_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT exception_records_severity_check CHECK (((severity)::text = ANY (ARRAY[('INFO'::character varying)::text, ('WARNING'::character varying)::text, ('ERROR'::character varying)::text, ('CRITICAL'::character varying)::text]))),
    CONSTRAINT exception_records_status_check CHECK (((status)::text = ANY (ARRAY[('OPEN'::character varying)::text, ('PROCESSING'::character varying)::text, ('RESOLVED'::character varying)::text, ('IGNORED'::character varying)::text])))
);


--
-- Name: files; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.files (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    owner_user_id uuid NOT NULL,
    folder_id uuid,
    parent_file_id uuid,
    version_no integer DEFAULT 1 NOT NULL,
    file_name character varying(500) NOT NULL,
    file_type character varying(32) NOT NULL,
    mime_type character varying(200) NOT NULL,
    size_bytes bigint NOT NULL,
    sha256 character(64) NOT NULL,
    object_key text NOT NULL,
    source_type character varying(16) DEFAULT 'UPLOAD'::character varying NOT NULL,
    status character varying(16) DEFAULT 'UPLOADED'::character varying NOT NULL,
    parser_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    deleted_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT files_size_bytes_check CHECK ((size_bytes >= 0)),
    CONSTRAINT files_source_type_check CHECK (((source_type)::text = ANY (ARRAY[('UPLOAD'::character varying)::text, ('IMPORT'::character varying)::text, ('GENERATED'::character varying)::text]))),
    CONSTRAINT files_status_check CHECK (((status)::text = ANY (ARRAY[('UPLOADING'::character varying)::text, ('UPLOADED'::character varying)::text, ('PROCESSING'::character varying)::text, ('READY'::character varying)::text, ('FAILED'::character varying)::text, ('DELETED'::character varying)::text]))),
    CONSTRAINT files_version_no_check CHECK ((version_no > 0))
);


--
-- Name: folders; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.folders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    owner_user_id uuid NOT NULL,
    parent_id uuid,
    name character varying(200) NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    deleted_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT folders_check CHECK (((parent_id IS NULL) OR (parent_id <> id)))
);


--
-- Name: index_jobs; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.index_jobs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    resource_type character varying(16) NOT NULL,
    resource_id uuid NOT NULL,
    target character varying(16) NOT NULL,
    index_version integer NOT NULL,
    status character varying(16) DEFAULT 'QUEUED'::character varying NOT NULL,
    error_code character varying(100),
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT index_jobs_index_version_check CHECK ((index_version > 0)),
    CONSTRAINT index_jobs_resource_type_check CHECK (((resource_type)::text = ANY (ARRAY[('PAPER'::character varying)::text, ('KNOWLEDGE'::character varying)::text, ('QA'::character varying)::text, ('SKILL'::character varying)::text]))),
    CONSTRAINT index_jobs_status_check CHECK (((status)::text = ANY (ARRAY[('QUEUED'::character varying)::text, ('RUNNING'::character varying)::text, ('SUCCEEDED'::character varying)::text, ('FAILED'::character varying)::text]))),
    CONSTRAINT index_jobs_target_check CHECK (((target)::text = ANY (ARRAY[('ELASTICSEARCH'::character varying)::text, ('MILVUS'::character varying)::text])))
);


--
-- Name: knowledge_items; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.knowledge_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    owner_user_id uuid,
    visibility character varying(16) DEFAULT 'PRIVATE'::character varying NOT NULL,
    source_type character varying(16) NOT NULL,
    file_id uuid,
    paper_id uuid,
    title text NOT NULL,
    summary text,
    content_object_key text,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    review_status character varying(16) DEFAULT 'DRAFT'::character varying NOT NULL,
    index_version integer DEFAULT 0 NOT NULL,
    published_at timestamp(6) with time zone,
    deleted_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT knowledge_items_check CHECK (((((visibility)::text = 'PRIVATE'::text) AND (owner_user_id IS NOT NULL)) OR ((visibility)::text = 'PUBLIC'::text))),
    CONSTRAINT knowledge_items_check1 CHECK (((((source_type)::text = 'FILE'::text) AND (file_id IS NOT NULL)) OR (((source_type)::text = 'PAPER'::text) AND (paper_id IS NOT NULL)) OR ((source_type)::text = ANY (ARRAY[('MANUAL'::character varying)::text, ('WEB'::character varying)::text])))),
    CONSTRAINT knowledge_items_review_status_check CHECK (((review_status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('SUBMITTED'::character varying)::text, ('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text, ('PUBLISHED'::character varying)::text, ('OFFLINE'::character varying)::text]))),
    CONSTRAINT knowledge_items_source_type_check CHECK (((source_type)::text = ANY (ARRAY[('FILE'::character varying)::text, ('PAPER'::character varying)::text, ('MANUAL'::character varying)::text, ('WEB'::character varying)::text]))),
    CONSTRAINT knowledge_items_visibility_check CHECK (((visibility)::text = ANY (ARRAY[('PRIVATE'::character varying)::text, ('PUBLIC'::character varying)::text])))
);


--
-- Name: messages; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.messages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    conversation_id uuid NOT NULL,
    role character varying(16) NOT NULL,
    content text,
    content_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    sequence integer NOT NULL,
    status character varying(16) DEFAULT 'COMPLETED'::character varying NOT NULL,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT messages_role_check CHECK (((role)::text = ANY (ARRAY[('SYSTEM'::character varying)::text, ('USER'::character varying)::text, ('ASSISTANT'::character varying)::text, ('TOOL'::character varying)::text]))),
    CONSTRAINT messages_sequence_check CHECK ((sequence > 0)),
    CONSTRAINT messages_status_check CHECK (((status)::text = ANY (ARRAY[('PENDING'::character varying)::text, ('STREAMING'::character varying)::text, ('COMPLETED'::character varying)::text, ('FAILED'::character varying)::text])))
);


--
-- Name: model_calls; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.model_calls (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    task_id uuid,
    model_config_id uuid,
    provider_code character varying(64) NOT NULL,
    model_name character varying(200) NOT NULL,
    input_tokens integer DEFAULT 0 NOT NULL,
    output_tokens integer DEFAULT 0 NOT NULL,
    latency_ms integer,
    cost_minor bigint DEFAULT 0 NOT NULL,
    status character varying(16) NOT NULL,
    error_code character varying(100),
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    finished_at timestamp(6) with time zone,
    CONSTRAINT model_calls_cost_minor_check CHECK ((cost_minor >= 0)),
    CONSTRAINT model_calls_input_tokens_check CHECK ((input_tokens >= 0)),
    CONSTRAINT model_calls_latency_ms_check CHECK (((latency_ms IS NULL) OR (latency_ms >= 0))),
    CONSTRAINT model_calls_output_tokens_check CHECK ((output_tokens >= 0)),
    CONSTRAINT model_calls_status_check CHECK (((status)::text = ANY (ARRAY[('RUNNING'::character varying)::text, ('SUCCEEDED'::character varying)::text, ('FAILED'::character varying)::text, ('CANCELED'::character varying)::text])))
);


--
-- Name: model_configs; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.model_configs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    config_scope character varying(16) NOT NULL,
    owner_user_id uuid,
    provider_code character varying(64) NOT NULL,
    name character varying(120) NOT NULL,
    base_url text NOT NULL,
    model_name character varying(200) NOT NULL,
    capabilities jsonb DEFAULT '[]'::jsonb NOT NULL,
    settings jsonb DEFAULT '{}'::jsonb NOT NULL,
    default_for jsonb DEFAULT '[]'::jsonb NOT NULL,
    encrypted_api_key bytea,
    key_nonce bytea,
    key_version character varying(64),
    key_last_four character varying(8),
    allow_platform_fallback boolean DEFAULT false NOT NULL,
    external_processing_acknowledged_at timestamp(6) with time zone,
    status character varying(16) DEFAULT 'DRAFT'::character varying NOT NULL,
    last_verified_at timestamp(6) with time zone,
    last_error_code character varying(100),
    deleted_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    model_type_code character varying(64) DEFAULT 'chat'::character varying NOT NULL,
    is_account_api boolean DEFAULT false NOT NULL,
    CONSTRAINT model_configs_check CHECK (((((config_scope)::text = 'USER'::text) AND (owner_user_id IS NOT NULL)) OR (((config_scope)::text = 'PLATFORM'::text) AND (owner_user_id IS NULL)))),
    CONSTRAINT model_configs_check1 CHECK (((encrypted_api_key IS NULL) OR ((key_nonce IS NOT NULL) AND (key_version IS NOT NULL)))),
    CONSTRAINT model_configs_config_scope_check CHECK (((config_scope)::text = ANY (ARRAY[('PLATFORM'::character varying)::text, ('USER'::character varying)::text]))),
    CONSTRAINT model_configs_status_check CHECK (((status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('VERIFYING'::character varying)::text, ('ACTIVE'::character varying)::text, ('INVALID'::character varying)::text, ('DISABLED'::character varying)::text, ('DELETED'::character varying)::text])))
);


--
-- Name: model_providers; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.model_providers (
    code character varying(64) NOT NULL,
    name character varying(120) NOT NULL,
    default_base_url text,
    allow_custom_url boolean DEFAULT false NOT NULL,
    capabilities jsonb DEFAULT '[]'::jsonb NOT NULL,
    config_schema jsonb DEFAULT '{}'::jsonb NOT NULL,
    privacy_policy_url text,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    created_by uuid,
    CONSTRAINT model_providers_status_check CHECK (((status)::text = ANY (ARRAY[('ACTIVE'::character varying)::text, ('DISABLED'::character varying)::text])))
);


--
-- Name: model_types; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.model_types (
    code character varying(64) NOT NULL,
    name character varying(120) NOT NULL,
    description text,
    created_by uuid,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: notifications; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.notifications (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    notification_type character varying(64) NOT NULL,
    title character varying(300) NOT NULL,
    body text NOT NULL,
    payload jsonb DEFAULT '{}'::jsonb NOT NULL,
    read_at timestamp(6) with time zone,
    expires_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL
);


--
-- Name: organization_members; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.organization_members (
    organization_id uuid NOT NULL,
    user_id uuid NOT NULL,
    label character varying(100),
    joined_at timestamp(6) with time zone DEFAULT now() NOT NULL
);


--
-- Name: organizations; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.organizations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(200) NOT NULL,
    code character varying(64),
    description text,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_by uuid,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT organizations_status_check CHECK (((status)::text = ANY (ARRAY[('ACTIVE'::character varying)::text, ('DISABLED'::character varying)::text])))
);


--
-- Name: paper_favorites; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.paper_favorites (
    user_id uuid NOT NULL,
    paper_id uuid NOT NULL,
    folder_id uuid,
    note text,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL
);


--
-- Name: paper_reading_runs; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.paper_reading_runs (
    task_id uuid NOT NULL,
    user_id uuid NOT NULL,
    agent_version character varying(32) NOT NULL,
    status character varying(40) NOT NULL,
    source_type character varying(40) NOT NULL,
    source_metadata jsonb NOT NULL,
    speed_profile character varying(20) NOT NULL,
    execution_mode character varying(20) NOT NULL,
    paper_metadata jsonb NOT NULL,
    reading_result jsonb NOT NULL,
    scientific_analysis jsonb NOT NULL,
    experiment_analysis jsonb NOT NULL,
    reliability jsonb NOT NULL,
    flow_execution jsonb NOT NULL,
    timing jsonb NOT NULL,
    artifacts jsonb NOT NULL,
    warnings jsonb NOT NULL,
    completed_at timestamp with time zone,
    id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: papers; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.papers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    title text NOT NULL,
    normalized_title text NOT NULL,
    abstract text,
    authors jsonb DEFAULT '[]'::jsonb NOT NULL,
    venue character varying(300),
    publish_year integer,
    publish_date date,
    doi text,
    arxiv_id character varying(64),
    keywords jsonb DEFAULT '[]'::jsonb NOT NULL,
    research_areas jsonb DEFAULT '[]'::jsonb NOT NULL,
    pdf_url text,
    source_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    citation_count integer,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT papers_citation_count_check CHECK (((citation_count IS NULL) OR (citation_count >= 0))),
    CONSTRAINT papers_publish_year_check CHECK (((publish_year IS NULL) OR ((publish_year >= 1800) AND (publish_year <= 2200)))),
    CONSTRAINT papers_status_check CHECK (((status)::text = ANY (ARRAY[('ACTIVE'::character varying)::text, ('RETRACTED'::character varying)::text, ('DELETED'::character varying)::text])))
);


--
-- Name: patent_drafting_runs; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.patent_drafting_runs (
    task_id uuid NOT NULL,
    user_id uuid NOT NULL,
    agent_run_id character varying(160),
    status character varying(40) NOT NULL,
    workflow_mode character varying(20) NOT NULL,
    source_file_name character varying(255),
    selected_candidate_id character varying(80),
    selection_notes text,
    candidates jsonb NOT NULL,
    run_summary jsonb NOT NULL,
    artifacts jsonb NOT NULL,
    waiting_at timestamp with time zone,
    completed_at timestamp with time zone,
    id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: permissions; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.permissions (
    code character varying(160) NOT NULL,
    name character varying(120) NOT NULL,
    description text,
    risk_level smallint DEFAULT 0 NOT NULL,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT permissions_risk_level_check CHECK (((risk_level >= 0) AND (risk_level <= 3)))
);


--
-- Name: personal_knowledge_chunks; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.personal_knowledge_chunks (
    paper_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    chunk_index integer NOT NULL,
    page_no integer NOT NULL,
    content text NOT NULL,
    embedding jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    id uuid NOT NULL
);


--
-- Name: personal_knowledge_folders; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.personal_knowledge_folders (
    owner_user_id uuid NOT NULL,
    parent_folder_id uuid,
    name character varying(120) NOT NULL,
    description text,
    color character varying(16) NOT NULL,
    status character varying(16) NOT NULL,
    id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: personal_knowledge_papers; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.personal_knowledge_papers (
    owner_user_id uuid NOT NULL,
    folder_id uuid NOT NULL,
    source_type character varying(24) NOT NULL,
    platform_paper_id text,
    title text NOT NULL,
    authors jsonb NOT NULL,
    abstract text,
    publish_venue text,
    publish_year integer,
    source_url text,
    object_key text,
    original_file_name text,
    file_size bigint,
    metadata jsonb NOT NULL,
    status character varying(16) NOT NULL,
    id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: plans; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.plans (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code character varying(64) NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    price_minor bigint DEFAULT 0 NOT NULL,
    currency character(3) DEFAULT 'CNY'::bpchar NOT NULL,
    billing_period character varying(16) DEFAULT 'FREE'::character varying NOT NULL,
    features jsonb DEFAULT '{}'::jsonb NOT NULL,
    quota_rules jsonb DEFAULT '{}'::jsonb NOT NULL,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT plans_billing_period_check CHECK (((billing_period)::text = ANY (ARRAY[('FREE'::character varying)::text, ('MONTHLY'::character varying)::text, ('YEARLY'::character varying)::text, ('CUSTOM'::character varying)::text]))),
    CONSTRAINT plans_price_minor_check CHECK ((price_minor >= 0)),
    CONSTRAINT plans_status_check CHECK (((status)::text = ANY (ARRAY[('ACTIVE'::character varying)::text, ('DISABLED'::character varying)::text])))
);


--
-- Name: project_artifacts; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.project_artifacts (
    project_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    task_id uuid,
    parent_artifact_id uuid,
    version_no integer NOT NULL,
    artifact_type character varying(60) NOT NULL,
    name character varying(240) NOT NULL,
    object_key text,
    content_json jsonb NOT NULL,
    metadata jsonb NOT NULL,
    status character varying(20) NOT NULL,
    id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: project_documents; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.project_documents (
    project_id uuid NOT NULL,
    owner_user_id uuid NOT NULL,
    title character varying(200) NOT NULL,
    document_type character varying(40) NOT NULL,
    content text NOT NULL,
    content_json jsonb NOT NULL,
    current_version integer NOT NULL,
    status character varying(20) NOT NULL,
    id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: project_members; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.project_members (
    project_id uuid NOT NULL,
    user_id uuid NOT NULL,
    role character varying(20) NOT NULL,
    id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: projects; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.projects (
    owner_user_id uuid NOT NULL,
    name character varying(160) NOT NULL,
    description text,
    research_goal text,
    status character varying(20) NOT NULL,
    settings_json jsonb NOT NULL,
    id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: publication_requests; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.publication_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    requester_id uuid NOT NULL,
    subject_type character varying(16) NOT NULL,
    subject_id uuid NOT NULL,
    request_type character varying(16) DEFAULT 'PUBLISH'::character varying NOT NULL,
    status character varying(16) DEFAULT 'SUBMITTED'::character varying NOT NULL,
    submit_note text,
    reviewer_id uuid,
    review_comment text,
    reviewed_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT publication_requests_request_type_check CHECK (((request_type)::text = ANY (ARRAY[('PUBLISH'::character varying)::text, ('UPDATE'::character varying)::text, ('OFFLINE'::character varying)::text]))),
    CONSTRAINT publication_requests_status_check CHECK (((status)::text = ANY (ARRAY[('SUBMITTED'::character varying)::text, ('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text, ('CANCELED'::character varying)::text]))),
    CONSTRAINT publication_requests_subject_type_check CHECK (((subject_type)::text = ANY (ARRAY[('KNOWLEDGE'::character varying)::text, ('QA'::character varying)::text, ('SKILL'::character varying)::text])))
);


--
-- Name: qa_items; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.qa_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    owner_user_id uuid,
    visibility character varying(16) DEFAULT 'PRIVATE'::character varying NOT NULL,
    question text NOT NULL,
    answer text NOT NULL,
    domain character varying(100),
    difficulty character varying(16),
    sources jsonb DEFAULT '[]'::jsonb NOT NULL,
    quality_score numeric(5,2),
    version integer DEFAULT 1 NOT NULL,
    review_status character varying(16) DEFAULT 'DRAFT'::character varying NOT NULL,
    reviewer_id uuid,
    review_comment text,
    published_at timestamp(6) with time zone,
    deleted_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT qa_items_check CHECK (((((visibility)::text = 'PRIVATE'::text) AND (owner_user_id IS NOT NULL)) OR ((visibility)::text = 'PUBLIC'::text))),
    CONSTRAINT qa_items_quality_score_check CHECK (((quality_score IS NULL) OR ((quality_score >= (0)::numeric) AND (quality_score <= (100)::numeric)))),
    CONSTRAINT qa_items_review_status_check CHECK (((review_status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('SUBMITTED'::character varying)::text, ('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text, ('PUBLISHED'::character varying)::text, ('OFFLINE'::character varying)::text]))),
    CONSTRAINT qa_items_version_check CHECK ((version > 0)),
    CONSTRAINT qa_items_visibility_check CHECK (((visibility)::text = ANY (ARRAY[('PRIVATE'::character varying)::text, ('PUBLIC'::character varying)::text])))
);


--
-- Name: research_subscriptions; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.research_subscriptions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    name character varying(200) NOT NULL,
    subscription_type character varying(32) DEFAULT 'PAPER_FRONTIER'::character varying NOT NULL,
    query_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    schedule_cron character varying(100) NOT NULL,
    channels jsonb DEFAULT '["IN_APP"]'::jsonb NOT NULL,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    last_run_at timestamp(6) with time zone,
    next_run_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT research_subscriptions_status_check CHECK (((status)::text = ANY (ARRAY[('ACTIVE'::character varying)::text, ('PAUSED'::character varying)::text, ('DISABLED'::character varying)::text])))
);


--
-- Name: role_permissions; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.role_permissions (
    role_code character varying(64) NOT NULL,
    permission_code character varying(160) NOT NULL,
    effect character varying(8) DEFAULT 'ALLOW'::character varying NOT NULL,
    CONSTRAINT role_permissions_effect_check CHECK (((effect)::text = ANY (ARRAY[('ALLOW'::character varying)::text, ('DENY'::character varying)::text])))
);


--
-- Name: roles; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.roles (
    code character varying(64) NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT roles_status_check CHECK (((status)::text = ANY (ARRAY[('ACTIVE'::character varying)::text, ('DISABLED'::character varying)::text])))
);


--
-- Name: safe_model_configs; Type: VIEW; Schema: zhiyan; Owner: -
--

CREATE VIEW zhiyan.safe_model_configs AS
 SELECT id,
    config_scope,
    owner_user_id,
    provider_code,
    name,
    base_url,
    model_name,
    capabilities,
    settings,
    default_for,
    key_last_four,
    allow_platform_fallback,
    external_processing_acknowledged_at,
    status,
    last_verified_at,
    last_error_code,
    deleted_at,
    created_at,
    updated_at
   FROM zhiyan.model_configs;


--
-- Name: skills; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.skills (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    owner_user_id uuid,
    name character varying(200) NOT NULL,
    description text,
    visibility character varying(16) DEFAULT 'PRIVATE'::character varying NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    definition_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    review_status character varying(16) DEFAULT 'DRAFT'::character varying NOT NULL,
    reviewer_id uuid,
    review_comment text,
    reviewed_at timestamp(6) with time zone,
    published_at timestamp(6) with time zone,
    deleted_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT skills_check CHECK (((((visibility)::text = 'PRIVATE'::text) AND (owner_user_id IS NOT NULL)) OR ((visibility)::text = 'PUBLIC'::text))),
    CONSTRAINT skills_review_status_check CHECK (((review_status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('SUBMITTED'::character varying)::text, ('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text, ('OFFLINE'::character varying)::text]))),
    CONSTRAINT skills_version_check CHECK ((version > 0)),
    CONSTRAINT skills_visibility_check CHECK (((visibility)::text = ANY (ARRAY[('PRIVATE'::character varying)::text, ('PUBLIC'::character varying)::text])))
);


--
-- Name: system_settings; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.system_settings (
    setting_key character varying(150) NOT NULL,
    value_json jsonb NOT NULL,
    description text,
    updated_by uuid,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL
);


--
-- Name: task_events; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.task_events (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    task_id uuid NOT NULL,
    sequence bigint NOT NULL,
    event_type character varying(100) NOT NULL,
    payload jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT task_events_sequence_check CHECK ((sequence > 0))
);


--
-- Name: tasks; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.tasks (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    conversation_id uuid,
    task_type character varying(100) NOT NULL,
    agent_id uuid,
    agent_team_id uuid,
    model_config_id uuid,
    status character varying(20) DEFAULT 'QUEUED'::character varying NOT NULL,
    progress smallint DEFAULT 0 NOT NULL,
    current_step character varying(150),
    input_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    output_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    trace_summary jsonb DEFAULT '{}'::jsonb NOT NULL,
    retry_count smallint DEFAULT 0 NOT NULL,
    idempotency_key character varying(200),
    error_code character varying(100),
    safe_error_message text,
    started_at timestamp(6) with time zone,
    finished_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    project_id uuid,
    CONSTRAINT tasks_progress_check CHECK (((progress >= 0) AND (progress <= 100))),
    CONSTRAINT tasks_retry_count_check CHECK (((retry_count >= 0) AND (retry_count <= 10))),
    CONSTRAINT tasks_status_check CHECK (((status)::text = ANY (ARRAY[('QUEUED'::character varying)::text, ('RUNNING'::character varying)::text, ('WAITING_INPUT'::character varying)::text, ('SUCCEEDED'::character varying)::text, ('FAILED'::character varying)::text, ('CANCELED'::character varying)::text])))
);


--
-- Name: token_usage_records; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.token_usage_records (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    period_start date NOT NULL,
    source character varying(16) NOT NULL,
    model_name character varying(200),
    input_tokens bigint DEFAULT 0 NOT NULL,
    output_tokens bigint DEFAULT 0 NOT NULL,
    total_tokens bigint DEFAULT 0 NOT NULL,
    request_kind character varying(32) DEFAULT 'chat'::character varying NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: tools; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.tools (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code character varying(100) NOT NULL,
    name character varying(150) NOT NULL,
    category character varying(64) NOT NULL,
    description text,
    version integer DEFAULT 1 NOT NULL,
    config_json jsonb DEFAULT '{}'::jsonb NOT NULL,
    risk_level smallint DEFAULT 0 NOT NULL,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_by uuid,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT tools_risk_level_check CHECK (((risk_level >= 0) AND (risk_level <= 3))),
    CONSTRAINT tools_status_check CHECK (((status)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('ACTIVE'::character varying)::text, ('DISABLED'::character varying)::text]))),
    CONSTRAINT tools_version_check CHECK ((version > 0))
);


--
-- Name: user_quotas; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.user_quotas (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    quota_type character varying(64) NOT NULL,
    period_start timestamp(6) with time zone NOT NULL,
    period_end timestamp(6) with time zone NOT NULL,
    quota_limit bigint NOT NULL,
    used bigint DEFAULT 0 NOT NULL,
    reserved bigint DEFAULT 0 NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT user_quotas_check CHECK ((period_end > period_start)),
    CONSTRAINT user_quotas_quota_limit_check CHECK ((quota_limit >= 0)),
    CONSTRAINT user_quotas_reserved_check CHECK ((reserved >= 0)),
    CONSTRAINT user_quotas_used_check CHECK ((used >= 0))
);


--
-- Name: user_subscriptions; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.user_subscriptions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    plan_id uuid NOT NULL,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    starts_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    ends_at timestamp(6) with time zone,
    auto_renew boolean DEFAULT false NOT NULL,
    external_order_id character varying(200),
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT user_subscriptions_status_check CHECK (((status)::text = ANY (ARRAY[('TRIAL'::character varying)::text, ('ACTIVE'::character varying)::text, ('PAST_DUE'::character varying)::text, ('CANCELED'::character varying)::text, ('EXPIRED'::character varying)::text])))
);


--
-- Name: users; Type: TABLE; Schema: zhiyan; Owner: -
--

CREATE TABLE zhiyan.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    phone character varying(16) NOT NULL,
    password_hash text NOT NULL,
    role_code character varying(64) DEFAULT 'normal_user'::character varying NOT NULL,
    display_name character varying(100) NOT NULL,
    avatar_object_key text,
    status character varying(16) DEFAULT 'ACTIVE'::character varying NOT NULL,
    phone_verified_at timestamp(6) with time zone,
    mfa_enabled boolean DEFAULT false NOT NULL,
    profile jsonb DEFAULT '{}'::jsonb NOT NULL,
    session_version integer DEFAULT 1 NOT NULL,
    last_login_at timestamp(6) with time zone,
    deleted_at timestamp(6) with time zone,
    created_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    updated_at timestamp(6) with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_users_phone_format CHECK (((phone)::text ~ '^\+?[1-9][0-9]{7,14}$'::text)),
    CONSTRAINT users_status_check CHECK (((status)::text = ANY (ARRAY[('PENDING'::character varying)::text, ('ACTIVE'::character varying)::text, ('FROZEN'::character varying)::text, ('DELETED'::character varying)::text])))
);


--
-- Name: audit_logs log_id; Type: DEFAULT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.audit_logs ALTER COLUMN log_id SET DEFAULT nextval('knowledge_base.audit_logs_log_id_seq'::regclass);


--
-- Name: crawler_task_runs id; Type: DEFAULT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.crawler_task_runs ALTER COLUMN id SET DEFAULT nextval('knowledge_base.crawler_task_runs_id_seq'::regclass);


--
-- Name: service_accounts id; Type: DEFAULT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.service_accounts ALTER COLUMN id SET DEFAULT nextval('knowledge_base.service_accounts_id_seq'::regclass);


--
-- Name: user_collections id; Type: DEFAULT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.user_collections ALTER COLUMN id SET DEFAULT nextval('knowledge_base.user_collections_id_seq'::regclass);


--
-- Name: agent_jobs agent_jobs_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.agent_jobs
    ADD CONSTRAINT agent_jobs_pkey PRIMARY KEY (job_id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (log_id);


--
-- Name: collection_papers collection_papers_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.collection_papers
    ADD CONSTRAINT collection_papers_pkey PRIMARY KEY (collection_id, paper_id);


--
-- Name: crawler_task_runs crawler_task_runs_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.crawler_task_runs
    ADD CONSTRAINT crawler_task_runs_pkey PRIMARY KEY (id);


--
-- Name: dpo_generation_runs dpo_generation_runs_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.dpo_generation_runs
    ADD CONSTRAINT dpo_generation_runs_pkey PRIMARY KEY (run_id);


--
-- Name: dpo_pairs dpo_pairs_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.dpo_pairs
    ADD CONSTRAINT dpo_pairs_pkey PRIMARY KEY (dpo_pair_id);


--
-- Name: paper_chunks paper_chunks_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.paper_chunks
    ADD CONSTRAINT paper_chunks_pkey PRIMARY KEY (chunk_id);


--
-- Name: paper_fulltexts paper_fulltexts_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.paper_fulltexts
    ADD CONSTRAINT paper_fulltexts_pkey PRIMARY KEY (paper_id);


--
-- Name: papers papers_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.papers
    ADD CONSTRAINT papers_pkey PRIMARY KEY (id);


--
-- Name: qa_candidates qa_candidates_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.qa_candidates
    ADD CONSTRAINT qa_candidates_pkey PRIMARY KEY (candidate_id);


--
-- Name: qa_generation_runs qa_generation_runs_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.qa_generation_runs
    ADD CONSTRAINT qa_generation_runs_pkey PRIMARY KEY (run_id);


--
-- Name: qa_review_items qa_review_items_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.qa_review_items
    ADD CONSTRAINT qa_review_items_pkey PRIMARY KEY (review_item_id);


--
-- Name: qa_review_sessions qa_review_sessions_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.qa_review_sessions
    ADD CONSTRAINT qa_review_sessions_pkey PRIMARY KEY (review_session_id);


--
-- Name: search_index search_index_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.search_index
    ADD CONSTRAINT search_index_pkey PRIMARY KEY (paper_id);


--
-- Name: service_accounts service_accounts_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.service_accounts
    ADD CONSTRAINT service_accounts_pkey PRIMARY KEY (id);


--
-- Name: service_accounts service_accounts_username_key; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.service_accounts
    ADD CONSTRAINT service_accounts_username_key UNIQUE (username);


--
-- Name: upload_tasks upload_tasks_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.upload_tasks
    ADD CONSTRAINT upload_tasks_pkey PRIMARY KEY (task_id);


--
-- Name: user_collections user_collections_pkey; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.user_collections
    ADD CONSTRAINT user_collections_pkey PRIMARY KEY (id);


--
-- Name: user_collections user_collections_user_id_collection_name_key; Type: CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.user_collections
    ADD CONSTRAINT user_collections_user_id_collection_name_key UNIQUE (user_id, collection_name);


--
-- Name: agent_teams agent_teams_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.agent_teams
    ADD CONSTRAINT agent_teams_pkey PRIMARY KEY (id);


--
-- Name: agents agents_code_key; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.agents
    ADD CONSTRAINT agents_code_key UNIQUE (code);


--
-- Name: agents agents_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.agents
    ADD CONSTRAINT agents_pkey PRIMARY KEY (id);


--
-- Name: artifacts artifacts_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.artifacts
    ADD CONSTRAINT artifacts_pkey PRIMARY KEY (id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: conversations conversations_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.conversations
    ADD CONSTRAINT conversations_pkey PRIMARY KEY (id);


--
-- Name: evaluations evaluations_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.evaluations
    ADD CONSTRAINT evaluations_pkey PRIMARY KEY (id);


--
-- Name: exception_records exception_records_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.exception_records
    ADD CONSTRAINT exception_records_pkey PRIMARY KEY (id);


--
-- Name: files files_object_key_key; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.files
    ADD CONSTRAINT files_object_key_key UNIQUE (object_key);


--
-- Name: files files_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.files
    ADD CONSTRAINT files_pkey PRIMARY KEY (id);


--
-- Name: folders folders_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.folders
    ADD CONSTRAINT folders_pkey PRIMARY KEY (id);


--
-- Name: index_jobs index_jobs_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.index_jobs
    ADD CONSTRAINT index_jobs_pkey PRIMARY KEY (id);


--
-- Name: index_jobs index_jobs_resource_type_resource_id_target_index_version_key; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.index_jobs
    ADD CONSTRAINT index_jobs_resource_type_resource_id_target_index_version_key UNIQUE (resource_type, resource_id, target, index_version);


--
-- Name: knowledge_items knowledge_items_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.knowledge_items
    ADD CONSTRAINT knowledge_items_pkey PRIMARY KEY (id);


--
-- Name: messages messages_conversation_id_sequence_key; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.messages
    ADD CONSTRAINT messages_conversation_id_sequence_key UNIQUE (conversation_id, sequence);


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id);


--
-- Name: model_calls model_calls_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.model_calls
    ADD CONSTRAINT model_calls_pkey PRIMARY KEY (id);


--
-- Name: model_configs model_configs_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.model_configs
    ADD CONSTRAINT model_configs_pkey PRIMARY KEY (id);


--
-- Name: model_providers model_providers_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.model_providers
    ADD CONSTRAINT model_providers_pkey PRIMARY KEY (code);


--
-- Name: model_types model_types_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.model_types
    ADD CONSTRAINT model_types_pkey PRIMARY KEY (code);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: organization_members organization_members_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.organization_members
    ADD CONSTRAINT organization_members_pkey PRIMARY KEY (organization_id, user_id);


--
-- Name: organizations organizations_code_key; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.organizations
    ADD CONSTRAINT organizations_code_key UNIQUE (code);


--
-- Name: organizations organizations_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.organizations
    ADD CONSTRAINT organizations_pkey PRIMARY KEY (id);


--
-- Name: paper_favorites paper_favorites_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.paper_favorites
    ADD CONSTRAINT paper_favorites_pkey PRIMARY KEY (user_id, paper_id);


--
-- Name: papers papers_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.papers
    ADD CONSTRAINT papers_pkey PRIMARY KEY (id);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (code);


--
-- Name: academic_figure_runs pk_academic_figure_runs; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.academic_figure_runs
    ADD CONSTRAINT pk_academic_figure_runs PRIMARY KEY (id);


--
-- Name: arxiv_daily_runs pk_arxiv_daily_runs; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.arxiv_daily_runs
    ADD CONSTRAINT pk_arxiv_daily_runs PRIMARY KEY (id);


--
-- Name: document_versions pk_document_versions; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.document_versions
    ADD CONSTRAINT pk_document_versions PRIMARY KEY (id);


--
-- Name: paper_reading_runs pk_paper_reading_runs; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.paper_reading_runs
    ADD CONSTRAINT pk_paper_reading_runs PRIMARY KEY (id);


--
-- Name: patent_drafting_runs pk_patent_drafting_runs; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.patent_drafting_runs
    ADD CONSTRAINT pk_patent_drafting_runs PRIMARY KEY (id);


--
-- Name: personal_knowledge_chunks pk_personal_knowledge_chunks; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.personal_knowledge_chunks
    ADD CONSTRAINT pk_personal_knowledge_chunks PRIMARY KEY (id);


--
-- Name: personal_knowledge_folders pk_personal_knowledge_folders; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.personal_knowledge_folders
    ADD CONSTRAINT pk_personal_knowledge_folders PRIMARY KEY (id);


--
-- Name: personal_knowledge_papers pk_personal_knowledge_papers; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.personal_knowledge_papers
    ADD CONSTRAINT pk_personal_knowledge_papers PRIMARY KEY (id);


--
-- Name: project_artifacts pk_project_artifacts; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.project_artifacts
    ADD CONSTRAINT pk_project_artifacts PRIMARY KEY (id);


--
-- Name: project_documents pk_project_documents; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.project_documents
    ADD CONSTRAINT pk_project_documents PRIMARY KEY (id);


--
-- Name: project_members pk_project_members; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.project_members
    ADD CONSTRAINT pk_project_members PRIMARY KEY (id);


--
-- Name: projects pk_projects; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.projects
    ADD CONSTRAINT pk_projects PRIMARY KEY (id);


--
-- Name: plans plans_code_key; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.plans
    ADD CONSTRAINT plans_code_key UNIQUE (code);


--
-- Name: plans plans_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.plans
    ADD CONSTRAINT plans_pkey PRIMARY KEY (id);


--
-- Name: publication_requests publication_requests_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.publication_requests
    ADD CONSTRAINT publication_requests_pkey PRIMARY KEY (id);


--
-- Name: qa_items qa_items_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.qa_items
    ADD CONSTRAINT qa_items_pkey PRIMARY KEY (id);


--
-- Name: research_subscriptions research_subscriptions_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.research_subscriptions
    ADD CONSTRAINT research_subscriptions_pkey PRIMARY KEY (id);


--
-- Name: research_subscriptions research_subscriptions_user_id_name_key; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.research_subscriptions
    ADD CONSTRAINT research_subscriptions_user_id_name_key UNIQUE (user_id, name);


--
-- Name: role_permissions role_permissions_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.role_permissions
    ADD CONSTRAINT role_permissions_pkey PRIMARY KEY (role_code, permission_code);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (code);


--
-- Name: skills skills_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.skills
    ADD CONSTRAINT skills_pkey PRIMARY KEY (id);


--
-- Name: system_settings system_settings_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.system_settings
    ADD CONSTRAINT system_settings_pkey PRIMARY KEY (setting_key);


--
-- Name: task_events task_events_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.task_events
    ADD CONSTRAINT task_events_pkey PRIMARY KEY (id);


--
-- Name: task_events task_events_task_id_sequence_key; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.task_events
    ADD CONSTRAINT task_events_task_id_sequence_key UNIQUE (task_id, sequence);


--
-- Name: tasks tasks_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.tasks
    ADD CONSTRAINT tasks_pkey PRIMARY KEY (id);


--
-- Name: token_usage_records token_usage_records_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.token_usage_records
    ADD CONSTRAINT token_usage_records_pkey PRIMARY KEY (id);


--
-- Name: tools tools_code_key; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.tools
    ADD CONSTRAINT tools_code_key UNIQUE (code);


--
-- Name: tools tools_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.tools
    ADD CONSTRAINT tools_pkey PRIMARY KEY (id);


--
-- Name: academic_figure_runs uq_academic_figure_runs_task_id; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.academic_figure_runs
    ADD CONSTRAINT uq_academic_figure_runs_task_id UNIQUE (task_id);


--
-- Name: arxiv_daily_runs uq_arxiv_daily_runs_task_id; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.arxiv_daily_runs
    ADD CONSTRAINT uq_arxiv_daily_runs_task_id UNIQUE (task_id);


--
-- Name: document_versions uq_document_versions_document_version; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.document_versions
    ADD CONSTRAINT uq_document_versions_document_version UNIQUE (document_id, version_no);


--
-- Name: paper_reading_runs uq_paper_reading_runs_task_id; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.paper_reading_runs
    ADD CONSTRAINT uq_paper_reading_runs_task_id UNIQUE (task_id);


--
-- Name: patent_drafting_runs uq_patent_drafting_runs_task_id; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.patent_drafting_runs
    ADD CONSTRAINT uq_patent_drafting_runs_task_id UNIQUE (task_id);


--
-- Name: personal_knowledge_chunks uq_personal_kb_chunk_paper_index; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.personal_knowledge_chunks
    ADD CONSTRAINT uq_personal_kb_chunk_paper_index UNIQUE (paper_id, chunk_index);


--
-- Name: personal_knowledge_folders uq_personal_kb_folder_owner_name; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.personal_knowledge_folders
    ADD CONSTRAINT uq_personal_kb_folder_owner_name UNIQUE (owner_user_id, name);


--
-- Name: personal_knowledge_papers uq_personal_kb_paper_platform_folder; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.personal_knowledge_papers
    ADD CONSTRAINT uq_personal_kb_paper_platform_folder UNIQUE (owner_user_id, folder_id, platform_paper_id);


--
-- Name: project_members uq_project_members_project_user; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.project_members
    ADD CONSTRAINT uq_project_members_project_user UNIQUE (project_id, user_id);


--
-- Name: user_quotas user_quotas_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.user_quotas
    ADD CONSTRAINT user_quotas_pkey PRIMARY KEY (id);


--
-- Name: user_quotas user_quotas_user_id_quota_type_period_start_period_end_key; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.user_quotas
    ADD CONSTRAINT user_quotas_user_id_quota_type_period_start_period_end_key UNIQUE (user_id, quota_type, period_start, period_end);


--
-- Name: user_subscriptions user_subscriptions_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.user_subscriptions
    ADD CONSTRAINT user_subscriptions_pkey PRIMARY KEY (id);


--
-- Name: users users_phone_key; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.users
    ADD CONSTRAINT users_phone_key UNIQUE (phone);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: idx_audit_operate_time; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_audit_operate_time ON knowledge_base.audit_logs USING btree (operate_time);


--
-- Name: idx_audit_operate_type; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_audit_operate_type ON knowledge_base.audit_logs USING btree (operate_type);


--
-- Name: idx_audit_target; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_audit_target ON knowledge_base.audit_logs USING btree (target_resource_type, target_resource_id);


--
-- Name: idx_chunks_expire_time; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_chunks_expire_time ON knowledge_base.paper_chunks USING btree (chunk_expire_time);


--
-- Name: idx_chunks_paper; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_chunks_paper ON knowledge_base.paper_chunks USING btree (paper_id);


--
-- Name: idx_crawler_task_runs_start; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_crawler_task_runs_start ON knowledge_base.crawler_task_runs USING btree (task_start_time);


--
-- Name: idx_dpo_pairs_candidate; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_dpo_pairs_candidate ON knowledge_base.dpo_pairs USING btree (candidate_id);


--
-- Name: idx_dpo_pairs_chunk; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_dpo_pairs_chunk ON knowledge_base.dpo_pairs USING btree (chunk_id);


--
-- Name: idx_dpo_pairs_run; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_dpo_pairs_run ON knowledge_base.dpo_pairs USING btree (run_id);


--
-- Name: idx_paper_fulltexts_update_time; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_paper_fulltexts_update_time ON knowledge_base.paper_fulltexts USING btree (update_time);


--
-- Name: idx_papers_area; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_papers_area ON knowledge_base.papers USING btree (research_area);


--
-- Name: idx_papers_arxiv_id; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_papers_arxiv_id ON knowledge_base.papers USING btree (arxiv_id);


--
-- Name: idx_papers_delete_time; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_papers_delete_time ON knowledge_base.papers USING btree (delete_time);


--
-- Name: idx_papers_metadata_updated_at; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_papers_metadata_updated_at ON knowledge_base.papers USING btree (metadata_updated_at);


--
-- Name: idx_papers_parse_status; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_papers_parse_status ON knowledge_base.papers USING btree (parse_status);


--
-- Name: idx_papers_venue; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_papers_venue ON knowledge_base.papers USING btree (publish_venue);


--
-- Name: idx_papers_year; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_papers_year ON knowledge_base.papers USING btree (publish_year);


--
-- Name: idx_qa_candidates_chunk; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_qa_candidates_chunk ON knowledge_base.qa_candidates USING btree (chunk_id);


--
-- Name: idx_qa_candidates_review; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_qa_candidates_review ON knowledge_base.qa_candidates USING btree (review_submitted, created_at);


--
-- Name: idx_qa_candidates_run; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_qa_candidates_run ON knowledge_base.qa_candidates USING btree (run_id);


--
-- Name: idx_qa_review_items_decision; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_qa_review_items_decision ON knowledge_base.qa_review_items USING btree (current_decision);


--
-- Name: idx_qa_review_items_session; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_qa_review_items_session ON knowledge_base.qa_review_items USING btree (review_session_id);


--
-- Name: idx_qa_review_sessions_updated; Type: INDEX; Schema: knowledge_base; Owner: -
--

CREATE INDEX idx_qa_review_sessions_updated ON knowledge_base.qa_review_sessions USING btree (updated_at);


--
-- Name: idx_agent_teams_owner; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_agent_teams_owner ON zhiyan.agent_teams USING btree (owner_user_id, updated_at DESC) WHERE (owner_user_id IS NOT NULL);


--
-- Name: idx_artifacts_owner; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_artifacts_owner ON zhiyan.artifacts USING btree (owner_user_id, created_at DESC) WHERE (deleted_at IS NULL);


--
-- Name: idx_audit_actor; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_audit_actor ON zhiyan.audit_logs USING btree (actor_user_id, created_at DESC);


--
-- Name: idx_audit_resource; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_audit_resource ON zhiyan.audit_logs USING btree (resource_type, resource_id, created_at DESC);


--
-- Name: idx_audit_risk; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_audit_risk ON zhiyan.audit_logs USING btree (risk_level, created_at DESC) WHERE (risk_level >= 2);


--
-- Name: idx_conversations_user; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_conversations_user ON zhiyan.conversations USING btree (user_id, updated_at DESC);


--
-- Name: idx_evaluations_target; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_evaluations_target ON zhiyan.evaluations USING btree (target_type, target_id, created_at DESC);


--
-- Name: idx_exception_records_open; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_exception_records_open ON zhiyan.exception_records USING btree (severity, created_at DESC) WHERE ((status)::text = ANY (ARRAY[('OPEN'::character varying)::text, ('PROCESSING'::character varying)::text]));


--
-- Name: idx_files_owner_folder; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_files_owner_folder ON zhiyan.files USING btree (owner_user_id, folder_id, updated_at DESC) WHERE (deleted_at IS NULL);


--
-- Name: idx_files_sha256; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_files_sha256 ON zhiyan.files USING btree (sha256);


--
-- Name: idx_index_jobs_queue; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_index_jobs_queue ON zhiyan.index_jobs USING btree (status, target, created_at);


--
-- Name: idx_knowledge_owner; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_knowledge_owner ON zhiyan.knowledge_items USING btree (owner_user_id, updated_at DESC) WHERE (((visibility)::text = 'PRIVATE'::text) AND (deleted_at IS NULL));


--
-- Name: idx_knowledge_public; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_knowledge_public ON zhiyan.knowledge_items USING btree (review_status, published_at DESC) WHERE (((visibility)::text = 'PUBLIC'::text) AND (deleted_at IS NULL));


--
-- Name: idx_model_calls_task; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_model_calls_task ON zhiyan.model_calls USING btree (task_id) WHERE (task_id IS NOT NULL);


--
-- Name: idx_model_calls_user; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_model_calls_user ON zhiyan.model_calls USING btree (user_id, created_at DESC);


--
-- Name: idx_model_configs_owner_status; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_model_configs_owner_status ON zhiyan.model_configs USING btree (owner_user_id, status) WHERE ((config_scope)::text = 'USER'::text);


--
-- Name: idx_notifications_unread; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_notifications_unread ON zhiyan.notifications USING btree (user_id, created_at DESC) WHERE (read_at IS NULL);


--
-- Name: idx_organization_members_user; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_organization_members_user ON zhiyan.organization_members USING btree (user_id);


--
-- Name: idx_papers_title_fts; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_papers_title_fts ON zhiyan.papers USING gin (to_tsvector('simple'::regconfig, normalized_title));


--
-- Name: idx_papers_year; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_papers_year ON zhiyan.papers USING btree (publish_year DESC);


--
-- Name: idx_publication_requests_status; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_publication_requests_status ON zhiyan.publication_requests USING btree (status, created_at);


--
-- Name: idx_qa_owner; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_qa_owner ON zhiyan.qa_items USING btree (owner_user_id, updated_at DESC) WHERE (((visibility)::text = 'PRIVATE'::text) AND (deleted_at IS NULL));


--
-- Name: idx_qa_public; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_qa_public ON zhiyan.qa_items USING btree (domain, published_at DESC) WHERE (((visibility)::text = 'PUBLIC'::text) AND ((review_status)::text = 'PUBLISHED'::text));


--
-- Name: idx_research_subscriptions_due; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_research_subscriptions_due ON zhiyan.research_subscriptions USING btree (next_run_at) WHERE ((status)::text = 'ACTIVE'::text);


--
-- Name: idx_skills_owner; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_skills_owner ON zhiyan.skills USING btree (owner_user_id, updated_at DESC) WHERE ((owner_user_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: idx_skills_public; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_skills_public ON zhiyan.skills USING btree (review_status, published_at DESC) WHERE (((visibility)::text = 'PUBLIC'::text) AND (deleted_at IS NULL));


--
-- Name: idx_task_events_task; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_task_events_task ON zhiyan.task_events USING btree (task_id, sequence);


--
-- Name: idx_tasks_queue; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_tasks_queue ON zhiyan.tasks USING btree (status, created_at) WHERE ((status)::text = ANY (ARRAY[('QUEUED'::character varying)::text, ('RUNNING'::character varying)::text]));


--
-- Name: idx_tasks_user; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_tasks_user ON zhiyan.tasks USING btree (user_id, created_at DESC);


--
-- Name: idx_users_role_status; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX idx_users_role_status ON zhiyan.users USING btree (role_code, status, created_at DESC);


--
-- Name: ix_conversations_project_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_conversations_project_id ON zhiyan.conversations USING btree (project_id);


--
-- Name: ix_tasks_project_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_tasks_project_id ON zhiyan.tasks USING btree (project_id);


--
-- Name: ix_token_usage_records_user_period; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_token_usage_records_user_period ON zhiyan.token_usage_records USING btree (user_id, period_start);


--
-- Name: ix_zhiyan_academic_figure_runs_user_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_academic_figure_runs_user_id ON zhiyan.academic_figure_runs USING btree (user_id);


--
-- Name: ix_zhiyan_arxiv_daily_runs_category; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_arxiv_daily_runs_category ON zhiyan.arxiv_daily_runs USING btree (category);


--
-- Name: ix_zhiyan_arxiv_daily_runs_user_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_arxiv_daily_runs_user_id ON zhiyan.arxiv_daily_runs USING btree (user_id);


--
-- Name: ix_zhiyan_document_versions_document_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_document_versions_document_id ON zhiyan.document_versions USING btree (document_id);


--
-- Name: ix_zhiyan_paper_reading_runs_user_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_paper_reading_runs_user_id ON zhiyan.paper_reading_runs USING btree (user_id);


--
-- Name: ix_zhiyan_patent_drafting_runs_agent_run_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_patent_drafting_runs_agent_run_id ON zhiyan.patent_drafting_runs USING btree (agent_run_id);


--
-- Name: ix_zhiyan_patent_drafting_runs_user_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_patent_drafting_runs_user_id ON zhiyan.patent_drafting_runs USING btree (user_id);


--
-- Name: ix_zhiyan_personal_knowledge_chunks_owner_user_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_personal_knowledge_chunks_owner_user_id ON zhiyan.personal_knowledge_chunks USING btree (owner_user_id);


--
-- Name: ix_zhiyan_personal_knowledge_chunks_paper_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_personal_knowledge_chunks_paper_id ON zhiyan.personal_knowledge_chunks USING btree (paper_id);


--
-- Name: ix_zhiyan_personal_knowledge_folders_owner_user_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_personal_knowledge_folders_owner_user_id ON zhiyan.personal_knowledge_folders USING btree (owner_user_id);


--
-- Name: ix_zhiyan_personal_knowledge_folders_parent_folder_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_personal_knowledge_folders_parent_folder_id ON zhiyan.personal_knowledge_folders USING btree (parent_folder_id);


--
-- Name: ix_zhiyan_personal_knowledge_papers_folder_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_personal_knowledge_papers_folder_id ON zhiyan.personal_knowledge_papers USING btree (folder_id);


--
-- Name: ix_zhiyan_personal_knowledge_papers_owner_user_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_personal_knowledge_papers_owner_user_id ON zhiyan.personal_knowledge_papers USING btree (owner_user_id);


--
-- Name: ix_zhiyan_personal_knowledge_papers_platform_paper_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_personal_knowledge_papers_platform_paper_id ON zhiyan.personal_knowledge_papers USING btree (platform_paper_id);


--
-- Name: ix_zhiyan_project_artifacts_project_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_project_artifacts_project_id ON zhiyan.project_artifacts USING btree (project_id);


--
-- Name: ix_zhiyan_project_artifacts_task_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_project_artifacts_task_id ON zhiyan.project_artifacts USING btree (task_id);


--
-- Name: ix_zhiyan_project_documents_project_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_project_documents_project_id ON zhiyan.project_documents USING btree (project_id);


--
-- Name: ix_zhiyan_project_members_project_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_project_members_project_id ON zhiyan.project_members USING btree (project_id);


--
-- Name: ix_zhiyan_project_members_user_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_project_members_user_id ON zhiyan.project_members USING btree (user_id);


--
-- Name: ix_zhiyan_projects_owner_user_id; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE INDEX ix_zhiyan_projects_owner_user_id ON zhiyan.projects USING btree (owner_user_id);


--
-- Name: uq_folder_owner_parent_name; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE UNIQUE INDEX uq_folder_owner_parent_name ON zhiyan.folders USING btree (owner_user_id, COALESCE(parent_id, '00000000-0000-0000-0000-000000000000'::uuid), name) WHERE (deleted_at IS NULL);


--
-- Name: uq_papers_arxiv; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE UNIQUE INDEX uq_papers_arxiv ON zhiyan.papers USING btree (arxiv_id) WHERE (arxiv_id IS NOT NULL);


--
-- Name: uq_papers_doi; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE UNIQUE INDEX uq_papers_doi ON zhiyan.papers USING btree (lower(doi)) WHERE (doi IS NOT NULL);


--
-- Name: uq_platform_model_config_name; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE UNIQUE INDEX uq_platform_model_config_name ON zhiyan.model_configs USING btree (name) WHERE (((config_scope)::text = 'PLATFORM'::text) AND (deleted_at IS NULL));


--
-- Name: uq_tasks_user_idempotency; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE UNIQUE INDEX uq_tasks_user_idempotency ON zhiyan.tasks USING btree (user_id, idempotency_key) WHERE (idempotency_key IS NOT NULL);


--
-- Name: uq_user_active_subscription; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE UNIQUE INDEX uq_user_active_subscription ON zhiyan.user_subscriptions USING btree (user_id) WHERE ((status)::text = ANY (ARRAY[('TRIAL'::character varying)::text, ('ACTIVE'::character varying)::text, ('PAST_DUE'::character varying)::text]));


--
-- Name: uq_user_model_config_name; Type: INDEX; Schema: zhiyan; Owner: -
--

CREATE UNIQUE INDEX uq_user_model_config_name ON zhiyan.model_configs USING btree (owner_user_id, name) WHERE (((config_scope)::text = 'USER'::text) AND (deleted_at IS NULL));


--
-- Name: agent_teams trg_agent_teams_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_agent_teams_updated BEFORE UPDATE ON zhiyan.agent_teams FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: agents trg_agents_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_agents_updated BEFORE UPDATE ON zhiyan.agents FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: artifacts trg_artifacts_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_artifacts_updated BEFORE UPDATE ON zhiyan.artifacts FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: conversations trg_conversations_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_conversations_updated BEFORE UPDATE ON zhiyan.conversations FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: exception_records trg_exception_records_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_exception_records_updated BEFORE UPDATE ON zhiyan.exception_records FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: files trg_files_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_files_updated BEFORE UPDATE ON zhiyan.files FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: folders trg_folders_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_folders_updated BEFORE UPDATE ON zhiyan.folders FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: index_jobs trg_index_jobs_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_index_jobs_updated BEFORE UPDATE ON zhiyan.index_jobs FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: knowledge_items trg_knowledge_items_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_knowledge_items_updated BEFORE UPDATE ON zhiyan.knowledge_items FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: model_configs trg_model_configs_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_model_configs_updated BEFORE UPDATE ON zhiyan.model_configs FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: model_providers trg_model_providers_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_model_providers_updated BEFORE UPDATE ON zhiyan.model_providers FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: organizations trg_organizations_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_organizations_updated BEFORE UPDATE ON zhiyan.organizations FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: papers trg_papers_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_papers_updated BEFORE UPDATE ON zhiyan.papers FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: plans trg_plans_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_plans_updated BEFORE UPDATE ON zhiyan.plans FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: publication_requests trg_publication_requests_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_publication_requests_updated BEFORE UPDATE ON zhiyan.publication_requests FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: qa_items trg_qa_items_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_qa_items_updated BEFORE UPDATE ON zhiyan.qa_items FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: research_subscriptions trg_research_subscriptions_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_research_subscriptions_updated BEFORE UPDATE ON zhiyan.research_subscriptions FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: roles trg_roles_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_roles_updated BEFORE UPDATE ON zhiyan.roles FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: skills trg_skills_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_skills_updated BEFORE UPDATE ON zhiyan.skills FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: tasks trg_tasks_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_tasks_updated BEFORE UPDATE ON zhiyan.tasks FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: tools trg_tools_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_tools_updated BEFORE UPDATE ON zhiyan.tools FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: user_subscriptions trg_user_subscriptions_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_user_subscriptions_updated BEFORE UPDATE ON zhiyan.user_subscriptions FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: users trg_users_updated; Type: TRIGGER; Schema: zhiyan; Owner: -
--

CREATE TRIGGER trg_users_updated BEFORE UPDATE ON zhiyan.users FOR EACH ROW EXECUTE FUNCTION zhiyan.set_updated_at();


--
-- Name: collection_papers collection_papers_collection_id_fkey; Type: FK CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.collection_papers
    ADD CONSTRAINT collection_papers_collection_id_fkey FOREIGN KEY (collection_id) REFERENCES knowledge_base.user_collections(id) ON DELETE CASCADE;


--
-- Name: collection_papers collection_papers_paper_id_fkey; Type: FK CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.collection_papers
    ADD CONSTRAINT collection_papers_paper_id_fkey FOREIGN KEY (paper_id) REFERENCES knowledge_base.papers(id) ON DELETE CASCADE;


--
-- Name: dpo_pairs dpo_pairs_candidate_id_fkey; Type: FK CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.dpo_pairs
    ADD CONSTRAINT dpo_pairs_candidate_id_fkey FOREIGN KEY (candidate_id) REFERENCES knowledge_base.qa_candidates(candidate_id) ON DELETE CASCADE;


--
-- Name: dpo_pairs dpo_pairs_chunk_id_fkey; Type: FK CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.dpo_pairs
    ADD CONSTRAINT dpo_pairs_chunk_id_fkey FOREIGN KEY (chunk_id) REFERENCES knowledge_base.paper_chunks(chunk_id) ON DELETE CASCADE;


--
-- Name: dpo_pairs dpo_pairs_run_id_fkey; Type: FK CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.dpo_pairs
    ADD CONSTRAINT dpo_pairs_run_id_fkey FOREIGN KEY (run_id) REFERENCES knowledge_base.dpo_generation_runs(run_id) ON DELETE CASCADE;


--
-- Name: paper_chunks paper_chunks_paper_id_fkey; Type: FK CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.paper_chunks
    ADD CONSTRAINT paper_chunks_paper_id_fkey FOREIGN KEY (paper_id) REFERENCES knowledge_base.papers(id) ON DELETE CASCADE;


--
-- Name: paper_fulltexts paper_fulltexts_paper_id_fkey; Type: FK CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.paper_fulltexts
    ADD CONSTRAINT paper_fulltexts_paper_id_fkey FOREIGN KEY (paper_id) REFERENCES knowledge_base.papers(id) ON DELETE CASCADE;


--
-- Name: qa_candidates qa_candidates_chunk_id_fkey; Type: FK CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.qa_candidates
    ADD CONSTRAINT qa_candidates_chunk_id_fkey FOREIGN KEY (chunk_id) REFERENCES knowledge_base.paper_chunks(chunk_id) ON DELETE CASCADE;


--
-- Name: qa_candidates qa_candidates_run_id_fkey; Type: FK CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.qa_candidates
    ADD CONSTRAINT qa_candidates_run_id_fkey FOREIGN KEY (run_id) REFERENCES knowledge_base.qa_generation_runs(run_id) ON DELETE CASCADE;


--
-- Name: qa_review_items qa_review_items_candidate_id_fkey; Type: FK CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.qa_review_items
    ADD CONSTRAINT qa_review_items_candidate_id_fkey FOREIGN KEY (candidate_id) REFERENCES knowledge_base.qa_candidates(candidate_id) ON DELETE SET NULL;


--
-- Name: qa_review_items qa_review_items_review_session_id_fkey; Type: FK CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.qa_review_items
    ADD CONSTRAINT qa_review_items_review_session_id_fkey FOREIGN KEY (review_session_id) REFERENCES knowledge_base.qa_review_sessions(review_session_id) ON DELETE CASCADE;


--
-- Name: search_index search_index_paper_id_fkey; Type: FK CONSTRAINT; Schema: knowledge_base; Owner: -
--

ALTER TABLE ONLY knowledge_base.search_index
    ADD CONSTRAINT search_index_paper_id_fkey FOREIGN KEY (paper_id) REFERENCES knowledge_base.papers(id) ON DELETE CASCADE;


--
-- Name: agent_teams agent_teams_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.agent_teams
    ADD CONSTRAINT agent_teams_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: agents agents_created_by_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.agents
    ADD CONSTRAINT agents_created_by_fkey FOREIGN KEY (created_by) REFERENCES zhiyan.users(id) ON DELETE SET NULL;


--
-- Name: artifacts artifacts_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.artifacts
    ADD CONSTRAINT artifacts_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: artifacts artifacts_parent_artifact_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.artifacts
    ADD CONSTRAINT artifacts_parent_artifact_id_fkey FOREIGN KEY (parent_artifact_id) REFERENCES zhiyan.artifacts(id) ON DELETE SET NULL;


--
-- Name: artifacts artifacts_task_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.artifacts
    ADD CONSTRAINT artifacts_task_id_fkey FOREIGN KEY (task_id) REFERENCES zhiyan.tasks(id) ON DELETE SET NULL;


--
-- Name: audit_logs audit_logs_actor_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.audit_logs
    ADD CONSTRAINT audit_logs_actor_user_id_fkey FOREIGN KEY (actor_user_id) REFERENCES zhiyan.users(id) ON DELETE SET NULL;


--
-- Name: conversations conversations_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.conversations
    ADD CONSTRAINT conversations_user_id_fkey FOREIGN KEY (user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: evaluations evaluations_evaluated_by_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.evaluations
    ADD CONSTRAINT evaluations_evaluated_by_fkey FOREIGN KEY (evaluated_by) REFERENCES zhiyan.users(id) ON DELETE SET NULL;


--
-- Name: exception_records exception_records_handled_by_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.exception_records
    ADD CONSTRAINT exception_records_handled_by_fkey FOREIGN KEY (handled_by) REFERENCES zhiyan.users(id) ON DELETE SET NULL;


--
-- Name: exception_records exception_records_task_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.exception_records
    ADD CONSTRAINT exception_records_task_id_fkey FOREIGN KEY (task_id) REFERENCES zhiyan.tasks(id) ON DELETE SET NULL;


--
-- Name: exception_records exception_records_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.exception_records
    ADD CONSTRAINT exception_records_user_id_fkey FOREIGN KEY (user_id) REFERENCES zhiyan.users(id) ON DELETE SET NULL;


--
-- Name: files files_folder_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.files
    ADD CONSTRAINT files_folder_id_fkey FOREIGN KEY (folder_id) REFERENCES zhiyan.folders(id) ON DELETE SET NULL;


--
-- Name: files files_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.files
    ADD CONSTRAINT files_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: files files_parent_file_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.files
    ADD CONSTRAINT files_parent_file_id_fkey FOREIGN KEY (parent_file_id) REFERENCES zhiyan.files(id) ON DELETE SET NULL;


--
-- Name: academic_figure_runs fk_academic_figure_runs_task_id_tasks; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.academic_figure_runs
    ADD CONSTRAINT fk_academic_figure_runs_task_id_tasks FOREIGN KEY (task_id) REFERENCES zhiyan.tasks(id) ON DELETE CASCADE;


--
-- Name: arxiv_daily_runs fk_arxiv_daily_runs_task_id_tasks; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.arxiv_daily_runs
    ADD CONSTRAINT fk_arxiv_daily_runs_task_id_tasks FOREIGN KEY (task_id) REFERENCES zhiyan.tasks(id) ON DELETE CASCADE;


--
-- Name: document_versions fk_document_versions_created_by_users; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.document_versions
    ADD CONSTRAINT fk_document_versions_created_by_users FOREIGN KEY (created_by) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: document_versions fk_document_versions_document_id_project_documents; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.document_versions
    ADD CONSTRAINT fk_document_versions_document_id_project_documents FOREIGN KEY (document_id) REFERENCES zhiyan.project_documents(id) ON DELETE CASCADE;


--
-- Name: model_configs fk_model_configs_model_type; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.model_configs
    ADD CONSTRAINT fk_model_configs_model_type FOREIGN KEY (model_type_code) REFERENCES zhiyan.model_types(code);


--
-- Name: paper_reading_runs fk_paper_reading_runs_task_id_tasks; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.paper_reading_runs
    ADD CONSTRAINT fk_paper_reading_runs_task_id_tasks FOREIGN KEY (task_id) REFERENCES zhiyan.tasks(id) ON DELETE CASCADE;


--
-- Name: patent_drafting_runs fk_patent_drafting_runs_task_id_tasks; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.patent_drafting_runs
    ADD CONSTRAINT fk_patent_drafting_runs_task_id_tasks FOREIGN KEY (task_id) REFERENCES zhiyan.tasks(id) ON DELETE CASCADE;


--
-- Name: personal_knowledge_chunks fk_personal_knowledge_chunks_owner_user_id_users; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.personal_knowledge_chunks
    ADD CONSTRAINT fk_personal_knowledge_chunks_owner_user_id_users FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: personal_knowledge_chunks fk_personal_knowledge_chunks_paper_id_personal_knowledge_papers; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.personal_knowledge_chunks
    ADD CONSTRAINT fk_personal_knowledge_chunks_paper_id_personal_knowledge_papers FOREIGN KEY (paper_id) REFERENCES zhiyan.personal_knowledge_papers(id) ON DELETE CASCADE;


--
-- Name: personal_knowledge_folders fk_personal_knowledge_folders_owner_user_id_users; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.personal_knowledge_folders
    ADD CONSTRAINT fk_personal_knowledge_folders_owner_user_id_users FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: personal_knowledge_folders fk_personal_knowledge_folders_parent_folder_id_personal_b236; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.personal_knowledge_folders
    ADD CONSTRAINT fk_personal_knowledge_folders_parent_folder_id_personal_b236 FOREIGN KEY (parent_folder_id) REFERENCES zhiyan.personal_knowledge_folders(id) ON DELETE RESTRICT;


--
-- Name: personal_knowledge_papers fk_personal_knowledge_papers_folder_id_personal_knowled_e542; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.personal_knowledge_papers
    ADD CONSTRAINT fk_personal_knowledge_papers_folder_id_personal_knowled_e542 FOREIGN KEY (folder_id) REFERENCES zhiyan.personal_knowledge_folders(id) ON DELETE RESTRICT;


--
-- Name: personal_knowledge_papers fk_personal_knowledge_papers_owner_user_id_users; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.personal_knowledge_papers
    ADD CONSTRAINT fk_personal_knowledge_papers_owner_user_id_users FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: project_artifacts fk_project_artifacts_owner_user_id_users; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.project_artifacts
    ADD CONSTRAINT fk_project_artifacts_owner_user_id_users FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: project_artifacts fk_project_artifacts_parent_artifact_id_project_artifacts; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.project_artifacts
    ADD CONSTRAINT fk_project_artifacts_parent_artifact_id_project_artifacts FOREIGN KEY (parent_artifact_id) REFERENCES zhiyan.project_artifacts(id) ON DELETE SET NULL;


--
-- Name: project_artifacts fk_project_artifacts_project_id_projects; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.project_artifacts
    ADD CONSTRAINT fk_project_artifacts_project_id_projects FOREIGN KEY (project_id) REFERENCES zhiyan.projects(id) ON DELETE CASCADE;


--
-- Name: project_documents fk_project_documents_owner_user_id_users; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.project_documents
    ADD CONSTRAINT fk_project_documents_owner_user_id_users FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: project_documents fk_project_documents_project_id_projects; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.project_documents
    ADD CONSTRAINT fk_project_documents_project_id_projects FOREIGN KEY (project_id) REFERENCES zhiyan.projects(id) ON DELETE CASCADE;


--
-- Name: project_members fk_project_members_project_id_projects; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.project_members
    ADD CONSTRAINT fk_project_members_project_id_projects FOREIGN KEY (project_id) REFERENCES zhiyan.projects(id) ON DELETE CASCADE;


--
-- Name: project_members fk_project_members_user_id_users; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.project_members
    ADD CONSTRAINT fk_project_members_user_id_users FOREIGN KEY (user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: projects fk_projects_owner_user_id_users; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.projects
    ADD CONSTRAINT fk_projects_owner_user_id_users FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: folders folders_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.folders
    ADD CONSTRAINT folders_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: folders folders_parent_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.folders
    ADD CONSTRAINT folders_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES zhiyan.folders(id) ON DELETE CASCADE;


--
-- Name: knowledge_items knowledge_items_file_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.knowledge_items
    ADD CONSTRAINT knowledge_items_file_id_fkey FOREIGN KEY (file_id) REFERENCES zhiyan.files(id) ON DELETE SET NULL;


--
-- Name: knowledge_items knowledge_items_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.knowledge_items
    ADD CONSTRAINT knowledge_items_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: knowledge_items knowledge_items_paper_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.knowledge_items
    ADD CONSTRAINT knowledge_items_paper_id_fkey FOREIGN KEY (paper_id) REFERENCES zhiyan.papers(id) ON DELETE SET NULL;


--
-- Name: messages messages_conversation_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.messages
    ADD CONSTRAINT messages_conversation_id_fkey FOREIGN KEY (conversation_id) REFERENCES zhiyan.conversations(id) ON DELETE CASCADE;


--
-- Name: model_calls model_calls_model_config_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.model_calls
    ADD CONSTRAINT model_calls_model_config_id_fkey FOREIGN KEY (model_config_id) REFERENCES zhiyan.model_configs(id) ON DELETE SET NULL;


--
-- Name: model_calls model_calls_task_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.model_calls
    ADD CONSTRAINT model_calls_task_id_fkey FOREIGN KEY (task_id) REFERENCES zhiyan.tasks(id) ON DELETE SET NULL;


--
-- Name: model_calls model_calls_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.model_calls
    ADD CONSTRAINT model_calls_user_id_fkey FOREIGN KEY (user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: model_configs model_configs_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.model_configs
    ADD CONSTRAINT model_configs_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: model_configs model_configs_provider_code_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.model_configs
    ADD CONSTRAINT model_configs_provider_code_fkey FOREIGN KEY (provider_code) REFERENCES zhiyan.model_providers(code) ON DELETE RESTRICT;


--
-- Name: notifications notifications_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.notifications
    ADD CONSTRAINT notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: organization_members organization_members_organization_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.organization_members
    ADD CONSTRAINT organization_members_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES zhiyan.organizations(id) ON DELETE CASCADE;


--
-- Name: organization_members organization_members_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.organization_members
    ADD CONSTRAINT organization_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: organizations organizations_created_by_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.organizations
    ADD CONSTRAINT organizations_created_by_fkey FOREIGN KEY (created_by) REFERENCES zhiyan.users(id) ON DELETE SET NULL;


--
-- Name: paper_favorites paper_favorites_folder_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.paper_favorites
    ADD CONSTRAINT paper_favorites_folder_id_fkey FOREIGN KEY (folder_id) REFERENCES zhiyan.folders(id) ON DELETE SET NULL;


--
-- Name: paper_favorites paper_favorites_paper_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.paper_favorites
    ADD CONSTRAINT paper_favorites_paper_id_fkey FOREIGN KEY (paper_id) REFERENCES zhiyan.papers(id) ON DELETE CASCADE;


--
-- Name: paper_favorites paper_favorites_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.paper_favorites
    ADD CONSTRAINT paper_favorites_user_id_fkey FOREIGN KEY (user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: publication_requests publication_requests_requester_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.publication_requests
    ADD CONSTRAINT publication_requests_requester_id_fkey FOREIGN KEY (requester_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: publication_requests publication_requests_reviewer_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.publication_requests
    ADD CONSTRAINT publication_requests_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES zhiyan.users(id) ON DELETE SET NULL;


--
-- Name: qa_items qa_items_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.qa_items
    ADD CONSTRAINT qa_items_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: qa_items qa_items_reviewer_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.qa_items
    ADD CONSTRAINT qa_items_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES zhiyan.users(id) ON DELETE SET NULL;


--
-- Name: research_subscriptions research_subscriptions_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.research_subscriptions
    ADD CONSTRAINT research_subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: role_permissions role_permissions_permission_code_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.role_permissions
    ADD CONSTRAINT role_permissions_permission_code_fkey FOREIGN KEY (permission_code) REFERENCES zhiyan.permissions(code) ON DELETE CASCADE;


--
-- Name: role_permissions role_permissions_role_code_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.role_permissions
    ADD CONSTRAINT role_permissions_role_code_fkey FOREIGN KEY (role_code) REFERENCES zhiyan.roles(code) ON DELETE CASCADE;


--
-- Name: skills skills_owner_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.skills
    ADD CONSTRAINT skills_owner_user_id_fkey FOREIGN KEY (owner_user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: skills skills_reviewer_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.skills
    ADD CONSTRAINT skills_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES zhiyan.users(id) ON DELETE SET NULL;


--
-- Name: system_settings system_settings_updated_by_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.system_settings
    ADD CONSTRAINT system_settings_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES zhiyan.users(id) ON DELETE SET NULL;


--
-- Name: task_events task_events_task_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.task_events
    ADD CONSTRAINT task_events_task_id_fkey FOREIGN KEY (task_id) REFERENCES zhiyan.tasks(id) ON DELETE CASCADE;


--
-- Name: tasks tasks_agent_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.tasks
    ADD CONSTRAINT tasks_agent_id_fkey FOREIGN KEY (agent_id) REFERENCES zhiyan.agents(id) ON DELETE SET NULL;


--
-- Name: tasks tasks_agent_team_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.tasks
    ADD CONSTRAINT tasks_agent_team_id_fkey FOREIGN KEY (agent_team_id) REFERENCES zhiyan.agent_teams(id) ON DELETE SET NULL;


--
-- Name: tasks tasks_conversation_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.tasks
    ADD CONSTRAINT tasks_conversation_id_fkey FOREIGN KEY (conversation_id) REFERENCES zhiyan.conversations(id) ON DELETE SET NULL;


--
-- Name: tasks tasks_model_config_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.tasks
    ADD CONSTRAINT tasks_model_config_id_fkey FOREIGN KEY (model_config_id) REFERENCES zhiyan.model_configs(id) ON DELETE SET NULL;


--
-- Name: tasks tasks_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.tasks
    ADD CONSTRAINT tasks_user_id_fkey FOREIGN KEY (user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: token_usage_records token_usage_records_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.token_usage_records
    ADD CONSTRAINT token_usage_records_user_id_fkey FOREIGN KEY (user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: tools tools_created_by_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.tools
    ADD CONSTRAINT tools_created_by_fkey FOREIGN KEY (created_by) REFERENCES zhiyan.users(id) ON DELETE SET NULL;


--
-- Name: user_quotas user_quotas_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.user_quotas
    ADD CONSTRAINT user_quotas_user_id_fkey FOREIGN KEY (user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: user_subscriptions user_subscriptions_plan_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.user_subscriptions
    ADD CONSTRAINT user_subscriptions_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES zhiyan.plans(id) ON DELETE RESTRICT;


--
-- Name: user_subscriptions user_subscriptions_user_id_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.user_subscriptions
    ADD CONSTRAINT user_subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES zhiyan.users(id) ON DELETE CASCADE;


--
-- Name: users users_role_code_fkey; Type: FK CONSTRAINT; Schema: zhiyan; Owner: -
--

ALTER TABLE ONLY zhiyan.users
    ADD CONSTRAINT users_role_code_fkey FOREIGN KEY (role_code) REFERENCES zhiyan.roles(code) ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict MfPJwNmE8SVq6Bd3yNIfoIq7y1NMTXidJ58d3rSBOry2YKz1C6RLX91S7rwI6qN
