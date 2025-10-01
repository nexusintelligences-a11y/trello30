# Clone Completo do Notion - Especificações Técnicas

## Visão Geral da Arquitetura

O Notion é construído sobre uma **arquitetura baseada em blocos** onde tudo é um bloco. Cada bloco é uma unidade dinâmica de informação que pode ser transformada, movida e conectada livremente.

### Princípios Fundamentais

1. **Everything is a Block**: Texto, imagens, listas, linhas de banco de dados, páginas - tudo são blocos
2. **Block-Based Data Model**: Estrutura atômica que permite máxima flexibilidade
3. **Real-time Collaboration**: Sincronização em tempo real via WebSocket
4. **Hierarchical Structure**: Sistema de árvore de renderização (render tree)

---

## 1. SISTEMA DE BLOCOS (CORE)

### 1.1 Estrutura de Dados do Bloco

```typescript
interface Block {
  id: string; // UUID v4
  type: BlockType;
  properties: BlockProperties;
  content: string[]; // Array de IDs de blocos filhos
  parent: string | null; // ID do bloco pai
  createdTime: Date;
  lastEditedTime: Date;
  createdBy: string;
  lastEditedBy: string;
}

type BlockType = 
  // Blocos Básicos
  | 'text' 
  | 'page'
  | 'heading_1'
  | 'heading_2'
  | 'heading_3'
  | 'bulleted_list'
  | 'numbered_list'
  | 'todo'
  | 'toggle'
  | 'quote'
  | 'divider'
  | 'callout'
  // Blocos de Mídia
  | 'image'
  | 'video'
  | 'audio'
  | 'file'
  | 'bookmark'
  | 'code'
  | 'equation'
  // Blocos de Database
  | 'table'
  | 'board'
  | 'gallery'
  | 'list'
  | 'calendar'
  | 'timeline'
  // Blocos Avançados
  | 'synced_block'
  | 'template'
  | 'breadcrumb'
  | 'table_of_contents'
  | 'column'
  | 'column_list'
  // Embeds
  | 'embed'
  | 'pdf'
  | 'figma'
  | 'google_drive'
  | 'google_maps'
  | 'youtube'
  | 'twitter'
  | 'github'
  | 'codepen';

interface BlockProperties {
  title?: RichText[];
  checked?: boolean; // Para to-do
  language?: string; // Para code blocks
  url?: string; // Para bookmarks, embeds
  caption?: RichText[];
  color?: BlockColor;
  icon?: Icon;
  cover?: Cover;
  [key: string]: any; // Propriedades customizadas para databases
}
```

### 1.2 Rich Text System

```typescript
interface RichText {
  type: 'text' | 'mention' | 'equation';
  text?: {
    content: string;
    link?: { url: string };
  };
  mention?: {
    type: 'user' | 'page' | 'database' | 'date';
    [key: string]: any;
  };
  equation?: {
    expression: string;
  };
  annotations: {
    bold: boolean;
    italic: boolean;
    strikethrough: boolean;
    underline: boolean;
    code: boolean;
    color: TextColor;
  };
}

type TextColor = 
  | 'default' | 'gray' | 'brown' | 'orange' | 'yellow' 
  | 'green' | 'blue' | 'purple' | 'pink' | 'red'
  | 'gray_background' | 'brown_background' | 'orange_background'
  | 'yellow_background' | 'green_background' | 'blue_background'
  | 'purple_background' | 'pink_background' | 'red_background';
```

---

## 2. TIPOS DE BLOCOS BÁSICOS

### 2.1 Text Blocks

**Componentes necessários:**
- `TextBlock` - parágrafo padrão
- `Heading1Block` - título nível 1
- `Heading2Block` - título nível 2
- `Heading3Block` - título nível 3
- `QuoteBlock` - citação
- `CalloutBlock` - caixa de destaque com ícone

**Funcionalidades:**
- Editor de texto inline com formatação rica
- Suporte a markdown shortcuts (# para heading, * para lista, etc)
- Transformação entre tipos de bloco (Turn into)
- Arrastar e soltar para reordenar
- Indentação com Tab/Shift+Tab

### 2.2 List Blocks

**Componentes:**
- `BulletedListBlock`
- `NumberedListBlock`
- `TodoListBlock`
- `ToggleBlock`

**Funcionalidades:**
- Aninhamento infinito
- Toggle expand/collapse
- Checkbox funcional para to-dos
- Auto-numeração para listas numeradas
- Suporte a sub-itens

### 2.3 Database Blocks

**6 Views de Database:**

```typescript
interface Database {
  id: string;
  title: RichText[];
  properties: DatabaseProperty[];
  views: DatabaseView[];
  data: DatabaseRow[];
  icon?: Icon;
  cover?: Cover;
  description?: RichText[];
}

type DatabaseViewType = 
  | 'table'
  | 'board' // Kanban
  | 'gallery'
  | 'list'
  | 'calendar'
  | 'timeline';

interface DatabaseView {
  id: string;
  type: DatabaseViewType;
  name: string;
  filter?: Filter[];
  sort?: Sort[];
  groupBy?: string; // ID da propriedade
  properties: ViewProperty[]; // Quais propriedades mostrar
}
```

### 2.4 Property Types (Tipos de Propriedades)

```typescript
type PropertyType =
  // Básicos
  | 'title' // Sempre obrigatório
  | 'rich_text'
  | 'number'
  | 'select' // Dropdown único
  | 'multi_select' // Múltiplos valores
  | 'status' // Status workflow
  | 'date'
  | 'checkbox'
  | 'url'
  | 'email'
  | 'phone_number'
  // Avançados
  | 'people' // Usuários
  | 'files' // Upload de arquivos
  | 'relation' // Relação entre databases
  | 'rollup' // Agregação de relações
  | 'formula' // Cálculos
  | 'created_time'
  | 'created_by'
  | 'last_edited_time'
  | 'last_edited_by'
  // Novo (2025)
  | 'button' // Button property
  | 'unique_id'
  | 'verification';

interface DatabaseProperty {
  id: string;
  name: string;
  type: PropertyType;
  options?: SelectOption[]; // Para select/multi-select
  formula?: {
    expression: string;
  };
  relation?: {
    database_id: string;
    type: 'single_property' | 'dual_property';
  };
  rollup?: {
    relation_property_id: string;
    rollup_property_id: string;
    function: RollupFunction;
  };
}

type RollupFunction = 
  | 'count' | 'count_values' | 'empty' | 'not_empty'
  | 'unique' | 'show_unique' | 'percent_empty' | 'percent_not_empty'
  | 'sum' | 'average' | 'median' | 'min' | 'max' | 'range'
  | 'earliest_date' | 'latest_date' | 'date_range'
  | 'checked' | 'unchecked' | 'percent_checked' | 'percent_unchecked'
  | 'show_original';
```

### 2.5 Filter & Sort System

```typescript
interface Filter {
  property: string;
  condition: FilterCondition;
  value?: any;
}

type FilterCondition = 
  // Text
  | 'equals' | 'does_not_equal' | 'contains' | 'does_not_contain'
  | 'starts_with' | 'ends_with' | 'is_empty' | 'is_not_empty'
  // Number
  | 'equals' | 'does_not_equal' | 'greater_than' | 'less_than'
  | 'greater_than_or_equal_to' | 'less_than_or_equal_to'
  // Date
  | 'equals' | 'before' | 'after' | 'on_or_before' | 'on_or_after'
  | 'is_empty' | 'is_not_empty' | 'past_week' | 'past_month' | 'past_year'
  | 'next_week' | 'next_month' | 'next_year'
  // Checkbox
  | 'checked' | 'unchecked'
  // Select
  | 'equals' | 'does_not_equal' | 'is_empty' | 'is_not_empty'
  // Multi-select
  | 'contains' | 'does_not_contain' | 'is_empty' | 'is_not_empty';

interface Sort {
  property: string;
  direction: 'ascending' | 'descending';
}
```

---

## 3. BLOCOS DE MÍDIA

### 3.1 Image Block
- Upload de imagens
- URL externa
- Resize e crop
- Caption (legenda)
- Fullwidth/inline
- Lightbox ao clicar

### 3.2 Video Block
- Upload de vídeo
- Embed de YouTube, Vimeo, Loom
- Player integrado

### 3.3 Audio Block
- Upload de áudio
- Player de áudio

### 3.4 File Block
- Upload de qualquer arquivo
- Preview quando possível
- Download

### 3.5 Bookmark Block
- Preview de link com título, descrição e imagem
- Fetch de metadata

### 3.6 Code Block
```typescript
interface CodeBlockProperties {
  language: ProgrammingLanguage;
  code: string;
  caption?: string;
  showLineNumbers?: boolean;
}

type ProgrammingLanguage = 
  | 'javascript' | 'typescript' | 'python' | 'java' | 'c++' | 'c#'
  | 'ruby' | 'go' | 'rust' | 'php' | 'swift' | 'kotlin'
  | 'html' | 'css' | 'scss' | 'sql' | 'bash' | 'powershell'
  | 'json' | 'yaml' | 'xml' | 'markdown' | 'plain text';
```

**Funcionalidades:**
- Syntax highlighting
- Numeração de linhas
- Copy button
- Suporte a 60+ linguagens

### 3.7 Equation Block
- LaTeX/KaTeX para equações matemáticas
- Inline e block equations

---

## 4. BLOCOS AVANÇADOS

### 4.1 Synced Blocks
- Bloco original (source)
- Blocos sincronizados (synced)
- Atualização automática em todas as instâncias
- Indicador visual de sincronização

### 4.2 Template Button
```typescript
interface TemplateButton {
  label: string;
  template: Block[]; // Blocos a serem criados
  insertPosition: 'above' | 'below';
}
```

### 4.3 Table of Contents
- Geração automática baseada em headings
- Links clicáveis
- Atualização dinâmica

### 4.4 Breadcrumb
- Navegação hierárquica
- Mostra caminho da página atual

### 4.5 Column Layout
```typescript
interface ColumnList {
  columns: Column[];
  columnRatio?: number[]; // Ex: [1, 2] = 1/3 e 2/3
}

interface Column {
  id: string;
  content: string[]; // IDs dos blocos
}
```

---

## 5. EMBEDS (500+ Integrações)

### 5.1 Principais Embeds
- Google Drive (Docs, Sheets, Slides)
- Figma
- Miro
- Framer
- InVision
- PDF
- Google Maps
- Twitter/X
- GitHub Gist
- CodePen
- Loom
- Typeform
- Airtable
- Notion

### 5.2 Embed Block Structure
```typescript
interface EmbedBlock {
  type: 'embed';
  url: string;
  embedType: EmbedType;
  width?: number;
  height?: number;
  aspectRatio?: string;
  caption?: RichText[];
}
```

---

## 6. SISTEMA DE PÁGINAS

### 6.1 Page Structure
```typescript
interface Page {
  id: string;
  icon?: Icon;
  cover?: Cover;
  title: RichText[];
  content: string[]; // IDs dos blocos
  properties: Record<string, any>; // Se for página de database
  parent: Parent;
  archived: boolean;
  createdTime: Date;
  lastEditedTime: Date;
}

interface Icon {
  type: 'emoji' | 'file' | 'external';
  emoji?: string;
  url?: string;
}

interface Cover {
  type: 'file' | 'external' | 'gradient';
  url?: string;
  gradient?: string;
}

interface Parent {
  type: 'workspace' | 'page' | 'database';
  id?: string;
}
```

### 6.2 Page Features
- Ícone (emoji ou imagem)
- Capa (imagem ou gradiente)
- Título editável
- Hierarquia de páginas (infinita)
- Backlinks
- Page history (versionamento)

---

## 7. SIDEBAR & NAVEGAÇÃO

### 7.1 Sidebar Components
```typescript
interface Sidebar {
  workspaces: Workspace[];
  favorites: Page[];
  privatePages: Page[];
  sharedPages: Page[];
  templates: Template[];
  trash: Page[];
  settings: Settings;
}
```

### 7.2 Workspace Switcher
- Múltiplos workspaces
- Avatar do workspace
- Quick switch (Cmd/Ctrl + T)

### 7.3 Search & Quick Find
- Search global (Cmd/Ctrl + P)
- Busca em títulos, conteúdo e propriedades
- Histórico recente
- Sugestões inteligentes

---

## 8. EDITOR DE TEXTO

### 8.1 Inline Formatting
- **Bold** (Cmd+B)
- *Italic* (Cmd+I)
- ~~Strikethrough~~ (Cmd+Shift+S)
- `Code` (Cmd+E)
- [Link](url) (Cmd+K)
- Cores de texto e fundo
- Underline

### 8.2 Mentions
```typescript
type MentionType = 
  | 'user' // @pessoa
  | 'page' // Link para outra página
  | 'date' // Reminder de data
  | 'database'; // Link para database
```

### 8.3 Markdown Shortcuts
```
# + space = Heading 1
## + space = Heading 2
### + space = Heading 3
* + space = Bulleted list
1. + space = Numbered list
[] + space = To-do list
> + space = Quote
--- = Divider
`` = Code
$$$ = Equation
```

### 8.4 Slash Commands (/)
```typescript
interface SlashCommand {
  trigger: string;
  category: 'basic' | 'database' | 'media' | 'embed' | 'advanced';
  label: string;
  icon: string;
  action: () => void;
}
```

**Categorias:**
- **Basic**: Text, Page, To-do, Heading, List, etc
- **Database**: Table, Board, Gallery, List, Calendar, Timeline
- **Media**: Image, Video, Audio, File, Code, Equation
- **Embed**: 500+ apps
- **Advanced**: Table of contents, Breadcrumb, Template, Column

---

## 9. COLABORAÇÃO

### 9.1 Real-time Collaboration
```typescript
interface Presence {
  userId: string;
  userName: string;
  color: string;
  cursor?: {
    blockId: string;
    position: number;
  };
  selection?: {
    blockIds: string[];
  };
}
```

**Features:**
- Cursores de usuários em tempo real
- Indicadores de edição
- Notificação de mudanças
- WebSocket para sync

### 9.2 Comments
```typescript
interface Comment {
  id: string;
  blockId: string;
  userId: string;
  text: RichText[];
  resolved: boolean;
  createdTime: Date;
  replies: Comment[];
}
```

**Features:**
- Comentários inline
- Threads de discussão
- Resolve/unresolve
- @ mentions em comentários

### 9.3 Permissions
```typescript
type PermissionLevel = 
  | 'full_access' // Pode editar e compartilhar
  | 'can_edit' // Pode editar
  | 'can_comment' // Pode comentar
  | 'can_view'; // Apenas visualizar

interface PagePermission {
  type: 'user' | 'group' | 'public';
  id?: string;
  level: PermissionLevel;
}
```

### 9.4 Sharing
- Share to web (página pública)
- Share link (com permissões)
- Duplicate as template
- Export (Markdown, HTML, PDF)

---

## 10. DATABASES AVANÇADOS

### 10.1 Multiple Data Sources (2025)
```typescript
interface Database {
  dataSources: DataSource[];
}

interface DataSource {
  id: string;
  databaseId: string;
  filter?: Filter[];
}
```

### 10.2 Relations & Rollups
```typescript
// Relation
interface RelationProperty {
  type: 'relation';
  relation: {
    database_id: string;
    synced_property_id?: string;
  };
}

// Rollup (agregação de relation)
interface RollupProperty {
  type: 'rollup';
  rollup: {
    relation_property_id: string;
    rollup_property_id: string;
    function: RollupFunction;
  };
}
```

### 10.3 Formulas
```typescript
interface FormulaProperty {
  type: 'formula';
  formula: {
    expression: string;
  };
}

// Funções suportadas
const formulaFunctions = [
  // Math
  'abs', 'cbrt', 'ceil', 'exp', 'floor', 'ln', 'log10', 'log2',
  'max', 'min', 'round', 'sign', 'sqrt',
  
  // Strings
  'concat', 'contains', 'empty', 'format', 'length', 
  'replace', 'replaceAll', 'test', 'upper', 'lower',
  
  // Dates
  'date', 'dateAdd', 'dateSubtract', 'dateBetween',
  'formatDate', 'now', 'timestamp', 'fromTimestamp',
  'day', 'month', 'year', 'hour', 'minute',
  
  // Logic
  'if', 'and', 'or', 'not', 'equal', 'unequal',
  'larger', 'largerEq', 'smaller', 'smallerEq',
  
  // Arrays
  'map', 'filter', 'sort', 'reverse', 'join', 'slice',
];
```

### 10.4 Database Views Detalhadas

**Table View:**
- Resize colunas
- Reorder colunas
- Hide/show colunas
- Wrap/unwrap células
- Fixed header
- Horizontal scroll

**Board View (Kanban):**
- Group by Select/Status
- Drag & drop entre colunas
- Card preview customizável
- Hide empty columns
- Sub-groups

**Gallery View:**
- Grid de cards
- Card size (small, medium, large)
- Preview de imagem
- Fit image style

**List View:**
- Compact list
- Properties inline
- Group by qualquer propriedade

**Calendar View:**
- Group by date property
- Month/week view
- Create events por drag
- Time slots

**Timeline View:**
- Gantt chart
- Zoom levels (day, week, month, quarter, year)
- Dependencies (2025)
- Milestones

---

## 11. AUTOMATIONS (2025)

```typescript
interface Automation {
  id: string;
  name: string;
  trigger: Trigger;
  conditions?: Condition[];
  actions: Action[];
  enabled: boolean;
}

interface Trigger {
  type: 
    | 'page_created'
    | 'page_edited'
    | 'property_changed'
    | 'button_clicked'
    | 'scheduled'; // Futuro
  database_id?: string;
  property_id?: string;
}

interface Action {
  type:
    | 'set_property'
    | 'add_to_database'
    | 'send_notification'
    | 'edit_page'
    | 'call_webhook';
  parameters: Record<string, any>;
}
```

**Exemplos:**
- Quando status muda para "Done" → Enviar notificação
- Quando tarefa criada → Atribuir automaticamente
- Quando data passa → Mudar status

---

## 12. NOTION AI (2025)

```typescript
interface AIFeatures {
  // Writing
  improveWriting: (text: string) => Promise<string>;
  fixSpellingGrammar: (text: string) => Promise<string>;
  makeEasierToRead: (text: string) => Promise<string>;
  changeTone: (text: string, tone: Tone) => Promise<string>;
  
  // Generation
  brainstorm: (topic: string) => Promise<string[]>;
  blogPost: (topic: string) => Promise<string>;
  outline: (topic: string) => Promise<string>;
  socialMediaPost: (topic: string) => Promise<string>;
  creativeStory: (prompt: string) => Promise<string>;
  
  // Analysis
  summarize: (text: string) => Promise<string>;
  extractActionItems: (text: string) => Promise<string[]>;
  translate: (text: string, language: string) => Promise<string>;
  explain: (text: string) => Promise<string>;
  
  // Database
  autofill: (database_id: string, property_id: string) => Promise<void>;
  customAI: (prompt: string, context: any) => Promise<any>;
}

type Tone = 
  | 'professional' | 'casual' | 'straightforward' 
  | 'confident' | 'friendly';
```

---

## 13. TEMPLATES

### 13.1 Template System
```typescript
interface Template {
  id: string;
  name: string;
  description: string;
  category: TemplateCategory;
  icon: Icon;
  cover?: Cover;
  content: Block[];
  databases?: Database[];
  preview?: string;
}

type TemplateCategory =
  | 'personal'
  | 'company'
  | 'project_management'
  | 'design'
  | 'engineering'
  | 'product'
  | 'marketing'
  | 'hr'
  | 'sales'
  | 'support'
  | 'education';
```

### 13.2 Template Gallery
- Templates oficiais
- Templates da comunidade
- Duplicate template
- Customize e salve como template

---

## 14. IMPORTAÇÃO & EXPORTAÇÃO

### 14.1 Import From
- Markdown
- HTML
- Word (.docx)
- Google Docs
- Evernote
- Trello
- Asana
- Confluence
- CSV (para databases)

### 14.2 Export To
- Markdown & CSV
- HTML
- PDF
- Word

---

## 15. MOBILE & OFFLINE

### 15.1 Mobile Features
- App nativo (iOS e Android)
- Touch gestures
- Swipe actions
- Offline mode
- Push notifications
- Widget de iOS

### 15.2 Offline Sync
- RecordCache (IndexedDB/SQLite)
- TransactionQueue
- Conflict resolution
- Background sync

---

## 16. PERFORMANCE & OPTIMIZATION

### 16.1 Loading Strategy
```typescript
interface LoadingStrategy {
  // Carregamento inicial
  loadPageChunk: (pageId: string, limit: number) => Promise<Block[]>;
  
  // Lazy loading
  lazyLoadBlocks: (blockIds: string[]) => Promise<Block[]>;
  
  // Cache
  recordCache: Map<string, any>;
  
  // Prefetch
  prefetchLinks: (pageId: string) => Promise<void>;
}
```

### 16.2 Optimization
- Virtual scrolling para databases grandes
- Image lazy loading
- Code splitting
- Service Worker para offline
- Debounce para auto-save

---

## 17. SETTINGS & CUSTOMIZATION

### 17.1 User Settings
```typescript
interface UserSettings {
  // Appearance
  theme: 'light' | 'dark' | 'system';
  accentColor: string;
  font: 'default' | 'serif' | 'mono';
  
  // Editor
  showLineNumbers: boolean;
  spellCheck: boolean;
  autoSave: boolean;
  
  // Notifications
  emailNotifications: boolean;
  pushNotifications: boolean;
  notificationFilters: string[];
  
  // Language
  language: string;
  dateFormat: string;
  timeFormat: '12h' | '24h';
  startOfWeek: 'monday' | 'sunday';
}
```

### 17.2 Workspace Settings
- Nome e logo
- Membros e guests
- Billing
- Security (2FA, SSO)
- Integrations
- API keys

---

## 18. ATALHOS DE TECLADO

### 18.1 Essenciais
```typescript
const shortcuts = {
  // Navegação
  'cmd/ctrl + p': 'Quick find',
  'cmd/ctrl + [': 'Voltar',
  'cmd/ctrl + ]': 'Avançar',
  'cmd/ctrl + shift + l': 'Toggle dark mode',
  
  // Edição
  'cmd/ctrl + b': 'Bold',
  'cmd/ctrl + i': 'Italic',
  'cmd/ctrl + u': 'Underline',
  'cmd/ctrl + shift + s': 'Strikethrough',
  'cmd/ctrl + e': 'Code',
  'cmd/ctrl + k': 'Link',
  
  // Blocos
  'cmd/ctrl + opt + 0': 'Text',
  'cmd/ctrl + opt + 1': 'Heading 1',
  'cmd/ctrl + opt + 2': 'Heading 2',
  'cmd/ctrl + opt + 3': 'Heading 3',
  'cmd/ctrl + shift + 7': 'Numbered list',
  'cmd/ctrl + shift + 8': 'Bulleted list',
  'cmd/ctrl + shift + 9': 'Toggle list',
  
  // Ações
  'cmd/ctrl + d': 'Duplicate',
  'cmd/ctrl + shift + p': 'Move to',
  'cmd/ctrl + /': 'Comment',
  'esc': 'Select block',
  'cmd/ctrl + a': 'Select all',
  
  // Database
  'cmd/ctrl + enter': 'Open page',
  'opt/alt + click': 'Open in new tab',
};
```

---

## 19. STACK TECNOLÓGICA RECOMENDADA

### 19.1 Frontend
```typescript
const techStack = {
  framework: 'React 18+',
  language: 'TypeScript',
  styling: 'Tailwind CSS',
  stateManagement: 'Zustand ou Jotai',
  editor: 'ProseMirror ou Slate.js',
  richText: 'TipTap (baseado em ProseMirror)',
  dragAndDrop: '@dnd-kit',
  virtualScroll: '@tanstack/react-virtual',
  forms: 'React Hook Form',
  dates: 'date-fns',
  charts: 'recharts',
  markdown: 'remark/rehype',
  latex: 'KaTeX',
  codeHighlight: 'Prism.js ou Shiki',
};
```

### 19.2 Backend (Sugerido)
```typescript
const backend = {
  runtime: 'Node.js',
  framework: 'Express ou Fastify',
  database: 'PostgreSQL',
  cache: 'Redis',
  search: 'Elasticsearch ou MeiliSearch',
  storage: 'AWS S3 ou Cloudflare R2',
  realtime: 'Socket.io ou Pusher',
  queue: 'Bull (Redis)',
  auth: 'JWT + Refresh tokens',
};
```

---

## 20. COMPONENTES REACT PRINCIPAIS

### 20.1 Estrutura de Componentes

```typescript
// Core Components
<NotionApp>
  <Sidebar>
    <WorkspaceSwitcher