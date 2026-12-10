# Backlog dependency diagrams

Generated from `tools/backlog/stories.json`. An arrow `A --> B` means **A must be done before B**.

Solid boxes belong to the milestone. Grey boxes are stories from an earlier milestone that this milestone depends on. The number in square brackets is the dependency depth (0 = can start immediately).

## Overview: milestones

```mermaid
flowchart LR
  M0["M0 Foundation<br/>25 stories"]
  M1["M1 Core tasks (MVP)<br/>18 stories"]
  M2["M2 Auth & workspaces<br/>13 stories"]
  M3["M3 Board<br/>9 stories"]
  M4["M4 Organisation<br/>16 stories"]
  M5["M5 Collaboration<br/>12 stories"]
  M6["M6 Notifications & integrations<br/>9 stories"]
  M7["M7 Polish & quality<br/>7 stories"]
  M8["M8 Community & 1.0<br/>10 stories"]
  M0 -->|6| M1
  M0 -->|1| M2
  M0 -->|2| M7
  M0 -->|7| M8
  M1 -->|3| M3
  M1 -->|7| M4
  M1 -->|1| M5
  M1 -->|1| M6
  M1 -->|1| M7
  M1 -->|2| M8
  M2 -->|1| M4
  M2 -->|3| M5
  M2 -->|2| M8
  M3 -->|2| M4
  M3 -->|2| M7
  M4 -->|1| M6
  M5 -->|2| M6
  M6 -->|1| M5
```

## M0 Foundation (25 stories)

```mermaid
flowchart LR
  US001["US-001 Create the repository with README, li… [0]"]
  US002["US-002 Create the .NET solution with Domain,… [0]"]
  US003["US-003 Add central package management and sh… [1]"]
  US004["US-004 Enforce code style with .editorconfig… [2]"]
  US005["US-005 Create the Angular workspace with str… [0]"]
  US006["US-006 Start the whole stack locally through… [2]"]
  US007["US-007 Run API, PostgreSQL and web with a si… [2]"]
  US008["US-008 Build and test the backend in CI on e… [3]"]
  US009["US-009 Lint, test and build the frontend in… [1]"]
  US010["US-010 Deploy the Angular app to GitHub Page… [1]"]
  US011["US-011 Configure Dependabot [2]"]
  US012["US-012 Add architecture tests for the depend… [4]"]
  US013["US-013 Expose a health check endpoint [1]"]
  US014["US-014 Publish an OpenAPI document [1]"]
  US015["US-015 Generate the frontend API client from… [2]"]
  US016["US-016 Add structured logging with correlati… [1]"]
  US017["US-017 Return RFC 7807 problem details for e… [1]"]
  US018["US-018 Add issue and PR templates and a CONT… [1]"]
  US101["US-101 Create the Taskwright.AppHost project [2]"]
  US102["US-102 Create the Taskwright.ServiceDefaults… [1]"]
  US103["US-103 Follow logs and health of every part… [3]"]
  US104["US-104 Run database migrations through a sep… [1]"]
  US105["US-105 Provide .env.example and have docker-… [0]"]
  US118["US-118 Add ADRs 0001 to 0016 with a template… [1]"]
  US119["US-119 Ask in the PR template whether a chan… [2]"]
  US002 --> US003
  US003 --> US004
  US002 --> US006
  US102 --> US006
  US013 --> US007
  US104 --> US007
  US105 --> US007
  US002 --> US008
  US004 --> US008
  US005 --> US009
  US005 --> US010
  US003 --> US011
  US002 --> US012
  US008 --> US012
  US002 --> US013
  US002 --> US014
  US014 --> US015
  US005 --> US015
  US002 --> US016
  US002 --> US017
  US001 --> US018
  US002 --> US101
  US104 --> US101
  US002 --> US102
  US101 --> US103
  US102 --> US103
  US002 --> US104
  US001 --> US118
  US118 --> US119
  US018 --> US119
  classDef ext fill:#eee,stroke:#999,color:#333,stroke-dasharray:4 3
```

## M1 Core tasks (MVP) (18 stories)

```mermaid
flowchart LR
  US019["US-019 Create a project with a name [1]"]
  US020["US-020 Rename a project [2]"]
  US021["US-021 Archive and unarchive a project [2]"]
  US022["US-022 List my projects [2]"]
  US023["US-023 Create a task with a title in a proje… [3]"]
  US024["US-024 Add a description to a task [4]"]
  US025["US-025 Edit a task's title and description [5]"]
  US026["US-026 Change the status of a task [4]"]
  US027["US-027 Delete a task with confirmation [4]"]
  US028["US-028 See all tasks of a project in a list [4]"]
  US029["US-029 Show validation messages when input i… [2]"]
  US030["US-030 Show friendly empty and loading states [5]"]
  US031["US-031 Show a clear message when the API is… [1]"]
  US032["US-032 Protect task changes against concurre… [4]"]
  US033["US-033 Raise domain events for task creation… [5]"]
  US107["US-107 Map each bounded context to its own P… [1]"]
  US108["US-108 Add an architecture test that prevent… [5]"]
  US109["US-109 Wrap command and query handlers in de… [1]"]
  US002["US-002 Create the .NET solution with Domain,…<br/>(M0)"]:::ext
  US005["US-005 Create the Angular workspace with str…<br/>(M0)"]:::ext
  US012["US-012 Add architecture tests for the depend…<br/>(M0)"]:::ext
  US017["US-017 Return RFC 7807 problem details for e…<br/>(M0)"]:::ext
  US002 --> US019
  US019 --> US020
  US019 --> US021
  US019 --> US022
  US019 --> US023
  US021 --> US023
  US023 --> US024
  US023 --> US025
  US024 --> US025
  US023 --> US026
  US023 --> US027
  US023 --> US028
  US017 --> US029
  US022 --> US030
  US028 --> US030
  US005 --> US031
  US023 --> US032
  US023 --> US033
  US026 --> US033
  US027 --> US033
  US002 --> US107
  US012 --> US108
  US107 --> US108
  US002 --> US109
  classDef ext fill:#eee,stroke:#999,color:#333,stroke-dasharray:4 3
```

## M2 Auth & workspaces (13 stories)

```mermaid
flowchart LR
  US034["US-034 Register with email and password [0]"]
  US035["US-035 Log in and out [1]"]
  US036["US-036 Stay logged in via refresh tokens [2]"]
  US037["US-037 Reset my password by email [1]"]
  US038["US-038 Confirm my email address [1]"]
  US039["US-039 Edit my profile (name, avatar) [2]"]
  US040["US-040 Change my password [2]"]
  US041["US-041 Delete my account and data [2]"]
  US042["US-042 Create a personal workspace automatic… [1]"]
  US043["US-043 Isolate data to workspaces I belong to [2]"]
  US044["US-044 Rate limit login and register endpoin… [2]"]
  US045["US-045 Configure security headers and CORS f… [2]"]
  US046["US-046 Keep secrets out of the repo [1]"]
  US105["US-105 Provide .env.example and have docker-…<br/>(M0)"]:::ext
  US034 --> US035
  US035 --> US036
  US034 --> US037
  US034 --> US038
  US035 --> US039
  US035 --> US040
  US042 --> US041
  US034 --> US042
  US042 --> US043
  US035 --> US044
  US035 --> US045
  US105 --> US046
  classDef ext fill:#eee,stroke:#999,color:#333,stroke-dasharray:4 3
```

## M3 Board (9 stories)

```mermaid
flowchart LR
  US047["US-047 Create default columns for a new proj… [5]"]
  US048["US-048 Add, rename, reorder and delete colum… [6]"]
  US049["US-049 Show a Kanban board of a project [6]"]
  US050["US-050 Drag a task to another column [7]"]
  US051["US-051 Reorder tasks within a column [8]"]
  US052["US-052 Move a task through a keyboard-access… [8]"]
  US053["US-053 Set a work-in-progress limit per colu… [7]"]
  US054["US-054 Toggle between list and board view [7]"]
  US055["US-055 Persist board changes without a full… [8]"]
  US019["US-019 Create a project with a name<br/>(M1)"]:::ext
  US026["US-026 Change the status of a task<br/>(M1)"]:::ext
  US028["US-028 See all tasks of a project in a list<br/>(M1)"]:::ext
  US019 --> US047
  US026 --> US047
  US047 --> US048
  US047 --> US049
  US049 --> US050
  US050 --> US051
  US050 --> US052
  US048 --> US053
  US028 --> US054
  US049 --> US054
  US050 --> US055
  classDef ext fill:#eee,stroke:#999,color:#333,stroke-dasharray:4 3
```

## M4 Organisation (16 stories)

```mermaid
flowchart LR
  US056["US-056 Set a task priority [4]"]
  US057["US-057 Set a due date and highlight overdue… [4]"]
  US058["US-058 Create labels with colors per project [2]"]
  US059["US-059 Attach labels to a task [3]"]
  US060["US-060 Add subtasks to a task [4]"]
  US061["US-061 Complete subtasks and show progress o… [5]"]
  US062["US-062 Reorder subtasks [9]"]
  US063["US-063 Search tasks by text [5]"]
  US064["US-064 Filter by label, priority, assignee a… [5]"]
  US065["US-065 Sort by due date, priority or created… [5]"]
  US066["US-066 Save a filter as a named view [6]"]
  US067["US-067 Show a My tasks, Today and Upcoming o… [5]"]
  US068["US-068 Duplicate a task [5]"]
  US069["US-069 Move a task to another project [6]"]
  US070["US-070 Use pagination or infinite scroll on… [6]"]
  US071["US-071 Write descriptions in Markdown [5]"]
  US019["US-019 Create a project with a name<br/>(M1)"]:::ext
  US023["US-023 Create a task with a title in a proje…<br/>(M1)"]:::ext
  US024["US-024 Add a description to a task<br/>(M1)"]:::ext
  US028["US-028 See all tasks of a project in a list<br/>(M1)"]:::ext
  US043["US-043 Isolate data to workspaces I belong to<br/>(M2)"]:::ext
  US047["US-047 Create default columns for a new proj…<br/>(M3)"]:::ext
  US051["US-051 Reorder tasks within a column<br/>(M3)"]:::ext
  US023 --> US056
  US023 --> US057
  US019 --> US058
  US058 --> US059
  US023 --> US060
  US060 --> US061
  US060 --> US062
  US051 --> US062
  US028 --> US063
  US043 --> US063
  US059 --> US064
  US056 --> US064
  US057 --> US064
  US056 --> US065
  US057 --> US065
  US064 --> US066
  US065 --> US066
  US057 --> US067
  US060 --> US068
  US059 --> US068
  US059 --> US069
  US047 --> US069
  US028 --> US070
  US065 --> US070
  US024 --> US071
  classDef ext fill:#eee,stroke:#999,color:#333,stroke-dasharray:4 3
```

## M5 Collaboration (12 stories)

```mermaid
flowchart LR
  US072["US-072 Create a shared workspace [3]"]
  US073["US-073 Invite people by email [4]"]
  US074["US-074 Accept or decline an invitation [5]"]
  US075["US-075 Assign roles (owner, admin, member, v… [6]"]
  US076["US-076 Remove a member [7]"]
  US077["US-077 Assign a task to a workspace member [6]"]
  US078["US-078 Comment on a task [6]"]
  US079["US-079 Edit and delete my own comments [7]"]
  US080["US-080 Mention a teammate with @ [7]"]
  US081["US-081 See an activity feed per task [7]"]
  US082["US-082 See an activity feed per project [8]"]
  US083["US-083 Viewers can read but not change anyth… [7]"]
  US033["US-033 Raise domain events for task creation…<br/>(M1)"]:::ext
  US037["US-037 Reset my password by email<br/>(M2)"]:::ext
  US042["US-042 Create a personal workspace automatic…<br/>(M2)"]:::ext
  US043["US-043 Isolate data to workspaces I belong to<br/>(M2)"]:::ext
  US110["US-110 Write domain events to an outbox tabl…<br/>(M6)"]:::ext
  US042 --> US072
  US043 --> US072
  US072 --> US073
  US037 --> US073
  US073 --> US074
  US074 --> US075
  US075 --> US076
  US074 --> US077
  US074 --> US078
  US078 --> US079
  US078 --> US080
  US033 --> US081
  US110 --> US081
  US081 --> US082
  US075 --> US083
  classDef ext fill:#eee,stroke:#999,color:#333,stroke-dasharray:4 3
```

## M6 Notifications & integrations (9 stories)

```mermaid
flowchart LR
  US084["US-084 Notify me in-app when I am assigned a… [7]"]
  US085["US-085 Notify me when I am mentioned [8]"]
  US086["US-086 Remind me before a task is due [8]"]
  US087["US-087 Choose which notifications I receive… [9]"]
  US088["US-088 Mark notifications as read [8]"]
  US089["US-089 Deliver domain events reliably throug… [8]"]
  US090["US-090 Register webhooks for task events [8]"]
  US110["US-110 Write domain events to an outbox tabl… [6]"]
  US111["US-111 Process the outbox with retries, back… [7]"]
  US033["US-033 Raise domain events for task creation…<br/>(M1)"]:::ext
  US057["US-057 Set a due date and highlight overdue…<br/>(M4)"]:::ext
  US077["US-077 Assign a task to a workspace member<br/>(M5)"]:::ext
  US080["US-080 Mention a teammate with @<br/>(M5)"]:::ext
  US077 --> US084
  US110 --> US084
  US080 --> US085
  US110 --> US085
  US057 --> US086
  US084 --> US086
  US084 --> US087
  US085 --> US087
  US086 --> US087
  US084 --> US088
  US110 --> US089
  US111 --> US089
  US110 --> US090
  US111 --> US090
  US033 --> US110
  US110 --> US111
  classDef ext fill:#eee,stroke:#999,color:#333,stroke-dasharray:4 3
```

## M7 Polish & quality (7 stories)

```mermaid
flowchart LR
  US091["US-091 Make the whole app usable with keyboa… [9]"]
  US092["US-092 Switch between light and dark mode [0]"]
  US093["US-093 Make the app work well on mobile scre… [7]"]
  US094["US-094 Support Dutch and English [0]"]
  US095["US-095 Export my tasks as CSV or JSON [5]"]
  US096["US-096 Import tasks from CSV [6]"]
  US098["US-098 Cover the main user flows with Playwr… [3]"]
  US007["US-007 Run API, PostgreSQL and web with a si…<br/>(M0)"]:::ext
  US009["US-009 Lint, test and build the frontend in…<br/>(M0)"]:::ext
  US028["US-028 See all tasks of a project in a list<br/>(M1)"]:::ext
  US049["US-049 Show a Kanban board of a project<br/>(M3)"]:::ext
  US052["US-052 Move a task through a keyboard-access…<br/>(M3)"]:::ext
  US052 --> US091
  US049 --> US093
  US028 --> US095
  US095 --> US096
  US007 --> US098
  US009 --> US098
  classDef ext fill:#eee,stroke:#999,color:#333,stroke-dasharray:4 3
```

## M8 Community & 1.0 (10 stories)

```mermaid
flowchart LR
  US097["US-097 Offer a demo mode on GitHub Pages wit… [3]"]
  US099["US-099 Tag releases with generated changelog… [4]"]
  US100["US-100 Provide a good first issue list, arch… [2]"]
  US106["US-106 Write a self-hosting guide [3]"]
  US112["US-112 Publish multi-architecture API and we… [3]"]
  US113["US-113 Deploy the API image to Google Cloud… [4]"]
  US114["US-114 Run the live demo database on Neon [2]"]
  US115["US-115 Show a notice when the demo backend i… [5]"]
  US116["US-116 Fall back to demo mode when the live… [4]"]
  US117["US-117 Reset demo data on a schedule and res… [3]"]
  US007["US-007 Run API, PostgreSQL and web with a si…<br/>(M0)"]:::ext
  US015["US-015 Generate the frontend API client from…<br/>(M0)"]:::ext
  US018["US-018 Add issue and PR templates and a CONT…<br/>(M0)"]:::ext
  US031["US-031 Show a clear message when the API is…<br/>(M1)"]:::ext
  US044["US-044 Rate limit login and register endpoin…<br/>(M2)"]:::ext
  US046["US-046 Keep secrets out of the repo<br/>(M2)"]:::ext
  US104["US-104 Run database migrations through a sep…<br/>(M0)"]:::ext
  US105["US-105 Provide .env.example and have docker-…<br/>(M0)"]:::ext
  US118["US-118 Add ADRs 0001 to 0016 with a template…<br/>(M0)"]:::ext
  US015 --> US097
  US112 --> US099
  US118 --> US100
  US018 --> US100
  US007 --> US106
  US105 --> US106
  US007 --> US112
  US112 --> US113
  US104 --> US113
  US046 --> US114
  US031 --> US115
  US113 --> US115
  US097 --> US116
  US031 --> US116
  US114 --> US117
  US044 --> US117
  classDef ext fill:#eee,stroke:#999,color:#333,stroke-dasharray:4 3
```
