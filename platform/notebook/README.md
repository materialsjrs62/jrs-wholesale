# MYDIGI NOTEBOOK — Stage 1

A mobile-first private notebook app for Study, Personal and Business workspaces.

## Included in this stage
- Supabase email/password sign-in and account creation
- Private notebooks (Study, Personal, Business)
- Create and delete notebooks
- Create, edit and delete notes
- Create, complete and delete to-do tasks
- English, Hindi and Odia interface labels
- Supabase cloud persistence
- Row Level Security (RLS) policies on all three data tables

Group sharing, reminders, alarm behavior, attachments, business accounting/inventory workflows and paid plans are not part of this stage.

## 1. Prepare Supabase
1. Create/use a **test Supabase project** first.
2. Open SQL Editor.
3. Run `supabase/migrations/001_stage1_private_notebooks.sql`.
4. Confirm the tables `nb_notebooks`, `nb_notes` and `nb_tasks` exist and RLS is enabled.
5. Enable Email provider under Authentication → Providers. Configure email confirmation as desired.

The app imports the existing public Supabase client from `../shared/operational-backend.js`. That file contains the project's publishable/anon key only. Never put a service-role key in browser code.

## 2. Deploy / open
The app entry point is `index.html`. When the feature branch is merged to the GitHub Pages deployment branch, its expected path is:

`https://materialsjrs62.github.io/jrs-wholesale/platform/notebook/`

The app is not live from this feature branch until it is merged/deployed and the SQL migration has been run in the target Supabase project.

## 3. Pilot test checklist
- Create two separate test accounts.
- Account A creates a notebook, note and task.
- Account B signs in and verifies it cannot see Account A's data.
- Account B tries direct select/update/delete on a known Account A UUID; RLS should return no accessible row / reject writes.
- Account A edits a note, completes a task, signs out and signs back in; changes should persist.
- Verify all three language selectors and mobile layout.
- Test account deletion behavior before inviting pilot users.

## Data and privacy notes
- Stage 1 is private-only. The `group` template is intentionally not enabled.
- Deleting a notebook cascades to its notes and tasks.
- The browser uses Supabase Auth and RLS; do not rely on UI hiding for privacy.
- This is an early pilot, not a statutory accounting product or a guaranteed alarm/notification service.
