# Kanban Board Application

## Overview
A complete Kanban board project management system built with React, TypeScript, Vite, and shadcn/ui components. Features include customizable cards, labels, checklists, attachments, custom fields, and more.

## Project Architecture
- **Frontend**: React 18 + TypeScript + Vite
- **UI Framework**: shadcn/ui with Radix UI components
- **Styling**: Tailwind CSS
- **Routing**: React Router DOM
- **State Management**: TanStack React Query
- **Form Handling**: React Hook Form with Zod validation

## Tech Stack
- React 18.3.1
- TypeScript 5.8.3
- Vite 5.4.19
- Tailwind CSS 3.4.17
- shadcn/ui components
- React Router DOM 6.30.1
- TanStack React Query 5.83.0
- Lucide React icons

## Development Setup
The project is configured to run on Replit with the following settings:
- **Dev Server**: Port 5000
- **Host**: 0.0.0.0 (configured for Replit's proxy environment)
- **Workflow**: `npm run dev` starts the Vite development server

## Key Configuration
- Vite configured for Replit environment (port 5000, HMR enabled)
- Uses `--legacy-peer-deps` for npm install due to date-fns version conflicts

## Project Structure
```
src/
├── components/
│   ├── ui/              # shadcn/ui components
│   ├── card/            # Kanban card components
│   └── card-detail/     # Card detail modal sections
├── pages/
│   ├── Index.tsx        # Main Kanban board page
│   └── NotFound.tsx     # 404 page
├── data/
│   └── mockData.ts      # Mock data for demo
├── types/
│   └── kanban.ts        # TypeScript type definitions
├── hooks/               # Custom React hooks
├── lib/                 # Utility functions
├── App.tsx              # Main app component
└── main.tsx             # Entry point
```

## Features
- Drag-and-drop Kanban board interface
- Customizable cards with covers, labels, and avatars
- Card detail modals with sections for:
  - Attachments
  - Checklists
  - Custom fields
  - Due dates
  - Activity tracking
  - Member assignments
- Responsive design
- Portuguese language interface

## Recent Changes
- 2025-10-01: GitHub import successfully configured for Replit
  - Installed dependencies with `npm install --legacy-peer-deps` (381 packages)
  - Vite config already properly configured (port 5000, host 0.0.0.0, allowedHosts: true)
  - Set up "Start application" workflow running `npm run dev`
  - Added `start` and updated `preview` scripts with proper host/port configuration
  - Configured autoscale deployment
  - Application tested and verified working correctly

- 2025-10-01: Implemented complete Kanban board view system
  - **Editable Board Title**: Click on board title to edit name, saves on Enter or blur
  - **View Dropdown**: 6 different visualizations accessible via dropdown menu
  - **Multiple Views Implemented**:
    1. **Quadro (Board)**: Traditional Kanban board with lists and cards
    2. **Tabela (Table)**: Table view showing cards with columns for Card, List, Labels, Members, Due Date
    3. **Calendário (Calendar)**: Monthly calendar view with cards organized by due date
    4. **Painel (Dashboard)**: Analytics dashboard with statistics and charts
    5. **Cronograma (Timeline)**: Gantt-style timeline visualization for cards with dates
    6. **Mapa (Map)**: Map view showing cards with location information
  - **Filter Integration**: All views respect active filters from FilterSidebar
  - **Production Ready**: Fixed all Tailwind dynamic class issues with shared color mapping in `src/lib/labelColors.ts`
  - **Data-testid Coverage**: All interactive elements have test IDs for automated testing

- 2025-10-01: Fixed custom fields display on Kanban cards
  - **Custom Fields Now Visible**: Custom fields now appear as small badges on cards, matching Trello's design
  - **Badge-Style Display**: Fields display alongside other badges (date, checklist, attachments) in the bottom section of cards
  - **Type-Specific Icons**: Each custom field type has an appropriate icon (Hash for number, Type for text, CalendarDays for date, CheckCircle2 for checkbox, List for select)
  - **Color-Coded**: Custom fields use the configured color with opacity for visual distinction
  - **Truncated Display**: Long values are truncated with max-width and tooltip shows full field name and value
  - **Modal Integration**: CardCustomFieldsSection in the detail modal continues to work correctly for editing

- 2025-10-01: Simplified navigation for minimalist interface
  - **Removed Templates Page**: Eliminated unnecessary templates page from sidebar and routing
  - **Removed Home Page**: Eliminated unnecessary home page from sidebar and routing
  - **Single Focus**: Navigation now shows only "Quadros" (Boards) for a cleaner, more intuitive experience
  - **Cleaner Sidebar**: Minimalist sidebar with just the essential board management option

## Deployment
Configured for Replit Autoscale deployment:
- Build command: `npm run build`
- Run command: `npm run start`
- Preview command: `npm run preview` (also configured for host 0.0.0.0:5000)
