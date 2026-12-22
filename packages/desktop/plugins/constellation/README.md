# Constellation

Constellation maps AI conversations in the native OpenCode desktop. Start the preview from the repository root with your existing local OpenCode service running.

```sh
packages/desktop/scripts/constellation.sh --live --size 1440x900
```

The launcher uses Node.js to look up the loopback address registered by OpenCode. The desktop handles authentication. The preview has its own window and layout settings under `packages/desktop/target/constellation-live`. Chats in **OpenCode sessions** belong to your running OpenCode service.

Omit `--live` to see 20 OpenCode fixture conversations in six projects in a separate offline window. The offline starter map arranges them into example branches that you can edit. Click a star or tag to open the corresponding fixture transcript. Use `CONSTELLATION_PREVIEW_DIR` to override the launcher’s data directory.

## Conversations

In a conversation, the floating **Constellation** minimap marks your session in gold. Hover over another session’s dot to see its title, then click to switch to it. Click the title bar or empty space in the minimap to open the full map. Drag anywhere on the card to move it. Use the switch to the left of the Constellation title bar icon to hide or show the minimap. The app remembers its position and visibility.

The blue diamond marks the **parent**. Click the diamond or the parent’s name to open it. Root conversations show the project name instead. Scroll over the minimap to zoom from 55% to 150%. Zooming out reveals up to three levels of ancestry without changing the full map’s zoom.

Use **Ctrl+Alt+M** or the Constellation title bar button to switch between the map and OpenCode. In **OpenCode sessions**, the first layer shows projects with unarchived conversations. Click a project to see its conversations. Each independent conversation starts its own branch. Worktrees that share an OpenCode project ID stay together. If no project ID is available, the working directory identifies the group. The map reads the active server’s unarchived session list when you open it or choose **Refresh sessions**. If that read fails, the map shows the sessions already known to the desktop and flags that some branches may be missing.

- **Click** a conversation on the map, in search results or in the inspector to go straight to that session. The map matches the server and session IDs together.
- **Shift-click** or **right-click** to inspect a conversation. Follow the parent or any child from the inspector. **Focus** explores a branch on the map. The back arrow and **Esc** step out.
- **New child** creates a linked conversation on the active server when you choose **Create and open**. It starts with fresh context at the parent’s location. A child can have its own children. OpenCode’s subagent tool lets a parent continue work in an existing child. When a child finishes running, OpenCode can deliver its last reply to its parent and wake the parent.
- The plugin adds a message box to writable child pages opened from the map. **Send** starts or steers that child. **Parent** goes up one conversation. The map never sends a prompt on open. Child drafts stay in window memory while switching branches, up to eight drafts of 32,768 characters each.
- Forks appear under the conversation they were copied from. They run independently. **Set parent on map** groups independent conversations locally within their project. It cannot change server lineage, share history or trigger replies. Choose **Remove map link** to undo it.

## Organize the map

In **Clusters** or **Tree**, drag the circle on the **left** of a conversation tag. The tag stays put while the dot and preview line follow the pointer. Release over empty space or press **Esc** to cancel. Click the circle to search by conversation, branch or project, even when the destination is hidden.

- **Same project:** Drop an independent chat onto a gold-highlighted conversation to nest it under that branch. To remove a map parent, drop onto the project or the return area at the top. Red means the drop is blocked. Children and forks keep their original parents.
- **Different projects:** Drop onto a conversation to connect it, or onto a project with several chats to choose one. **Clusters** shows a faint strand of mist between them. **Tree** shows a dashed blue line. Both conversations keep their parents. Inspect either end to open the other chat or choose **Remove connection**.
- **Position and order:** Drag the tag itself to move it with your pointer. Its lines follow it. Dragging a tag never changes its parent or adds a connection. In either **Tree** orientation, drop the tag on a line between siblings to save their order in both views. Unpin a conversation before moving it.

Map edits never send prompts, share history or trigger replies. When AI context is enabled, the next model request uses the saved relationships. **Undo drop** reverses the last move, reorder, link or removal.

## AI context

Right-click a project or conversation, choose **AI context**, then **Save all**. Changes across tabs stay in the draft until saved. The scope applies to the whole project. **Off** is the installation default. **Project** lets the model see the project and current chat, their notes, and nearby chat titles, run status and notes. **Linked** adds the directions allowed under **Links** when both projects choose Linked. **Hide this chat from AI context** excludes a conversation in both directions and stops the ancestor path there.

Use the project note for a shared goal and a chat note for findings. Each holds up to 600 characters. Clear the field and save to delete a note. The offline sample uses separate files and never sends context to a model.

- **Settings → Default for new projects**: choose Off or Project once. Projects already on the map keep their settings when you change the default. Unlisted projects use the default, including projects first seen after a restore. New chats inherit their project’s mode.
- **Preview**: check what the chat receives automatically, what is available on request and who can read its full note. Rings mark the selected chat in gold, nearby chats in green, connected sources in blue, decision sources in purple and excluded chats in gray. Refresh sessions if the index is incomplete.
- **Links**: new connections start as map references. Set **Receive** and **Send** independently: **None**, **Title** (includes project name and run status), or **+ Note** (includes full chat note access). Receiving only means “Depends on”; enabling both means “Collaborates”. Access stays one hop deep. The other project’s note stays private. Selecting None clears permission for individual decisions in that direction. Existing 0.2 links between Linked projects retain their previous two-way note access. Re-enabling Linked restores saved permissions; removing and recreating a connection starts fresh.

### Decisions

During an enabled conversation the model can use `constellation_propose` to suggest a durable decision. The tool saves a local draft in `proposals/`; the call arguments can appear in the originating chat. This uses the current model run and can add a tool step. It never scans old transcripts, publishes a decision, sends a prompt or wakes another chat. Disable suggestions per project in **Settings**. Up to 128 suggestions can await review.

Open **Decisions** in the source chat or project. Review and edit a suggestion or add a decision from a chat. Choose a stable topic, value, optional reason, audience (nearby chats or whole project), and a 30, 90 or 180 day review interval. Choose **Approve in draft → Save all**. The source title and reason are shareable. To publish to a direct connection, enable at least Title for sending and select each decision in Links. Replacements require a new selection. Pin important decisions, confirm a review, retire outdated decisions or replace them while retaining history.

Different values under the same topic (ignoring case and repeated spaces in the topic) trigger a potential conflict. This compares structured decisions, not free-form notes or messages. Overdue and conflicting values are withheld from automatic context. They remain available through a flagged lookup for review. The project inspector compares branches together; each model request compares only decisions that chat may receive.

The OpenCode V2 server must load `server.js` from the plugin directory alongside the Desktop installation. A GUI-only preview with `--plugin-dir` does not register the server hook. The server reads the stable local Desktop profile (`RUNE_DIRS_ROOT` for isolated runs). Remote maps are unsupported. The hook uses the requesting session, even when the map is closed. It includes up to three ancestors, children, siblings with a common conversation parent, direct connections and decisions per group. A read-only `constellation_context` lookup returns full allowed notes, decisions and additional entries eight at a time.

The server reads `native-v3.json`, `context-v1.json` and session metadata. It never retrieves other transcripts. The model provider receives the shared context. The lookup stores a receipt and expands it for the next request only. Turning off sharing stops future injection; it cannot recall earlier requests or remove text already quoted in replies.

## Views

Choose **Auto-arrange** beside the zoom controls to restore the automatic layout and fit it on screen. In **Clusters** this arranges the current level and its visible stars. In **Tree** it arranges the current subtree, including collapsed descendants. Pinned positions, parent links, sibling order and the other view’s layout are preserved. **Fit map** changes only the camera.

**Clusters** shows hierarchies as nested groups. **Layers** selects one to four generations. **Auto** shows three at normal zoom and adjusts with the camera. Small stars stay clickable when their labels do not fit. Zoom toward a conversation to enter its branch and zoom out to return. Each branch has its own coordinate system, so you can explore deeper than four generations. Drag empty space to pan, drag a cluster to move it, or pin it in the inspector.

**Tree** shows the same relationships vertically or horizontally. Each project has a separate tree. Larger branches carry more parallel traces. Hover a conversation to follow its path. Drag **Detail** to trace the branches in or out, or choose **Expand** and **Collapse** in the inspector. Tree detail and cluster layers are independent.

While the live map is open, a successful subagent call sends a blue-white stream from parent to child. A child report entering the parent’s inbox sends a gold stream back. **Clusters** shows sparkling dust and **Tree** briefly adds a curved bridge with pulses. Both conversations must be visible. Reduced motion shows a temporary static indicator. Busy sessions, forks and local map links alone never trigger these effects.

The workspace chooser also retains the two original topic demos, **Sample conversations** and **Robotics sample**. Their fictional categories and reference links are separate from the OpenCode session map.

## Local data and rendering

Each source stores its own layout in the plugin data directory. Version 3 starts a fresh layout for conversation hierarchies and leaves the earlier folder layout files intact.

Projects and conversations with more descendants glow brighter and have more surrounding stars, even when deeper layers are hidden. Each visible cloud simulates 32–200 particles under gravity. The sky shader draws distant stars and layers of gas, dust and light. Smaller branches use lightweight star markers. Dense clusters preview up to 16 children per parent and 64 nested stars per cloud. Focus or search to reach the others. Pause motion with the camera controls. Reduced motion completes labels immediately and disables glints, particle movement, parallax and transitions.

The map uses [Press Start 2P](https://fonts.google.com/specimen/Press+Start+2P) for tag names and [Share Tech Mono](https://fonts.google.com/specimen/Share+Tech+Mono) for the rest of the interface. The desktop supplies its own fonts in editable fields and for unsupported characters. The two bundled outline sets come from the supplied TTF and Share Tech Mono, with source details in `press.js` and `tech.js`. See the [Press Start 2P license](press-OFL.txt) and [Share Tech Mono license](tech-OFL.txt).
