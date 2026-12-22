# Constellation

Constellation maps OpenCode Desktop conversations by project and branch. In **0.6.0**, you can preview what a chat receives, control each direction of a cross-project link and review decisions before sharing them. **AI context starts off.** Connecting chats never copies their transcripts or starts a reply.

For an existing Desktop installation, [download Constellation 0.6.0](https://github.com/sazzina/opencode-constellation/releases/download/v0.6.0/constellation.zip) and follow the [standalone install guide](https://github.com/sazzina/opencode-constellation/tree/v0.6.0#install). The [release page](https://github.com/sazzina/opencode-constellation/releases/tag/v0.6.0) includes a SHA-256 checksum and upgrade notes.

## Run the preview

From `packages/desktop`, choose one command:

```sh
# Offline fixture
scripts/constellation.sh --size 1440x900

# Existing local OpenCode service
scripts/constellation.sh --live --size 1440x900
```

The **offline fixture** has 20 conversations in six projects. Open a star or tag to read its fixture transcript. Try **AI context** and add a decision manually. Sample settings are separate and no context goes to a model.

The **live preview** uses Node.js to find the loopback address registered by OpenCode. Desktop handles authentication. **OpenCode sessions** shows real chats from that service. Creating a child or sending a prompt affects the live server.

The launcher sets `RUNE_DIRS_ROOT` to `target/constellation-preview` or `target/constellation-live`. Override it with `CONSTELLATION_PREVIEW_DIR`. The launcher loads the GUI with `--plugin-dir`; it does not install `server.js` or change the running service’s data directory. See [Server integration](#server-integration) to enable context for model requests.

## Conversations

Click the floating **Constellation** minimap’s title, its gold dot or empty space to open the full map. A gold **You are here** label marks the conversation you came from in both **Clusters** and **Tree**. The map reveals it if it was offscreen or inside a collapsed branch. Inspecting another conversation leaves the marker on your original chat.

Hover over another session’s dot to see its title, then click to switch to it. Drag anywhere on the card to move it. Use the switch to the left of the Constellation title bar icon to hide or show the minimap. The app remembers its position and visibility.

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

Right-click a local project or conversation and choose **AI context**. Changes across **Settings**, **Preview**, **Links** and **Decisions** stay in a draft until you choose **Save all**. **Cancel** discards the draft.

### Settings and preview

| Project mode | What the model can use |
| --- | --- |
| **Off** (default) | Nothing from the map. Saved notes and decisions stay local. |
| **Project** | The project and current chat, their notes, nearby chat titles, run status and notes, plus approved decisions for this chat. |
| **Linked** | Project context plus the information you allow on each direct cross-project connection. Both projects must choose **Linked**. |

Nearby chats are ancestors, direct children and siblings with a common conversation parent. Independent root chats can still share a project note and decisions addressed to the whole project. **Hide this chat from AI context** excludes the chat in both directions and stops the ancestor path there.

In **Settings**, add a project goal or a chat finding (up to 600 characters per note). Clear a note and save to remove it. **Default for new projects** accepts **Off** or **Project**. Existing projects on the map keep their modes. Unlisted projects use the default, and new chats inherit their project’s mode.

Before saving, open **Preview** on a chat. **Receives** separates automatic entries from details the model can look up. **Note readers** lists everyone who can access the full note. Use **Refresh sessions** if the list is incomplete. Map rings mark the selected chat in gold, nearby chats in green, linked sources in blue, decision sources in purple and excluded chats in gray.

### Cross-project links

Drag the blue circle on a chat’s tag to a chat in another project. **New connections are map references only.** Open **AI context → Links** on either chat to set **Receive** and **Send** independently. The project view lists links; edit them from a chat.

| Permission | What crosses the link in that direction |
| --- | --- |
| **None** | Nothing. Choosing this also clears any decisions selected for this direction. |
| **Title** | Chat title, project name and run status. You can select individual decisions separately. |
| **+ Note** | Everything in **Title**, plus access to the full chat note. |

For example, if a viewer depends on a simulation, open **Links** in the viewer chat. Set **Receive** to **+ Note** and **Send** to **None**. The viewer can read the simulation chat’s note. The simulation gets nothing back. Access stops at the connected chat and never includes the other project’s note or branches.

**Upgrading from 0.2.0:** Existing connections between two Linked projects keep two-way note access. Choose **Map reference only** to clear both directions. Switching to **Project** pauses cross-project sharing; returning to **Linked** restores saved permissions. Removing and recreating a connection starts fresh.

### Shared decisions

The AI can suggest a decision during an enabled chat using `constellation_propose`. Suggestions stay in a private local inbox until you review them. The tool can add a step to the current run, and its arguments may appear in the source chat. It never scans old transcripts or approves anything. To stop suggestions for a project, choose **Settings → AI suggestions → Off**.

1. Open **Decisions** on the project or source chat. Choose **Review** to edit a suggestion or **Dismiss** to reject it. To write your own, choose **Add decision** on a chat.
2. Enter a topic such as `Distance unit`, a value such as `metres` and an optional reason. Choose **Nearby chats** or **Whole project** and a review interval of 30, 90 or 180 days.
3. Choose **Approve in draft**, check **Preview**, then **Save all**. Recipients can see the source title and look up the reason.
4. To share just this decision and its reason with a linked viewer, open **Links** on the simulation chat. Set **Send** to **Title**, select **Share decision and reason** for that decision and choose **Save all**. The chat note stays private. Check **Preview → Receives** on the viewer.

### Conflicts and review dates

If two active decisions say `Distance unit: metres` and `Distance unit: feet`, **Decisions** flags both. Topic matching ignores case and extra spaces. The check covers structured decisions only. The project inspector compares all branches; a model request compares only decisions available to that chat.

Conflicting or overdue values are withheld from automatic context. A permitted lookup can still return them with a warning. **Confirm** renews the review interval. **Replace** or **Retire** an outdated decision at its source; the old value stays in **History**. Replacements need a new cross-project selection. **Pin** puts important decisions first.

### Server integration

Install the plugin directory with both `plugin.toml` and `server.js` under `~/.config/opencode/plugins/` or `$OPENCODE_CONFIG_DIR/plugins/`. The local OpenCode V2 server reads the stable Desktop profile by default. For an isolated run, start the server and Desktop with the same `RUNE_DIRS_ROOT`. Remote servers do not support AI context.

The `context` hook uses the requesting session ID even when the map is closed or another client is active. It reads session metadata, `native-v3.json` (layout and relationships) and `context-v1.json` (settings, notes and decisions). It never retrieves other transcripts. Up to 128 pending suggestions live separately in `proposals/`.

The selected model provider receives the permitted context. Each request includes up to three entries per group and note excerpts of up to 125 characters. The read-only `constellation_context` tool can retrieve full allowed notes, reasons and additional entries, eight at a time. The chat stores a lookup receipt; the server supplies the details to the next model request only.

To stop sharing, set **Default for new projects** and every enabled project to **Off**. Disabling the Desktop UI alone leaves the server hook active. Turning sharing off cannot retract data already sent or quoted in a reply.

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
