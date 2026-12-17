import { defineConfig } from './cli/defineConfig';

// Coasys semtree demo (REAL-MOSS-DEMO.md): one group with two dev tools, both UIs served by
// coasys/we apps/we-preview (VITE_WEAVE_ROLE=we on :8890, VITE_WEAVE_ROLE=poll-tool on :8891).
// The happ is Moss's example forum happ; neither tool uses it (all data goes over weave.semTrees).
export default defineConfig({
  toolCurations: [],
  groups: [
    {
      name: 'Semtree demo',
      networkSeed: 'coasys-semtree-demo-2026-12-17',
      icon: { type: 'filesystem', path: './example/ui/tennis_club.png' },
      creatingAgent: { agentIdx: 1, agentProfile: { nickname: 'Nico' } },
      joiningAgents: [],
      tools: [
        { name: 'Polls', instanceName: 'Polls', registeringAgent: 1, joiningAgents: [] },
        { name: 'We', instanceName: 'We', registeringAgent: 1, joiningAgents: [] },
      ],
    },
  ],
  tools: [
    {
      name: 'Polls',
      subtitle: 'Poll tool on weave.semTrees',
      description: 'Publishes Poll trees and declares close/reopen operations',
      icon: { type: 'filesystem', path: './example/ui/icon.png' },
      source: { type: 'localhost', happPath: './example/workdir/example-applet.happ', uiPort: 8891 },
    },
    {
      name: 'We',
      subtitle: 'We app, scope backend on weave.semTrees',
      description: 'Draws the semtree VIEW Polls from whatever tool publishes Poll trees',
      icon: { type: 'filesystem', path: './example/ui/icon.png' },
      source: { type: 'localhost', happPath: './example/workdir/example-applet.happ', uiPort: 8890 },
    },
  ],
});
