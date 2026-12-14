# Genesis Tree 3.27

A LocalExile mod for Path of Exile 3.29 (LocalExile 0.7.3-beta) that puts the Breach Genesis Tree back to its 3.27
(Keepers of the Flame) strength:

- **3.27 node values.** 3.28 and 3.29 changed 52 Genesis Tree nodes. This mod gives each one its 3.27 stats when a
  Wombgift grows. Some examples:

  | Node | 3.29 | 3.27 (this mod) |
  |---|---|---|
  | Increased *X* Modifier Chance (14 nodes) | +300% | +1000% |
  | Reduced *X* Modifier Chance (14 nodes) | -60% | -80% |
  | Additional Item Chance (Equipment) | 25% | 50% |
  | Modifier Tier Rating (two nodes) | +20 | +50 |
  | Item Level | 25% chance of +1 | +1 |
  | Arterial Mesh / Throbbing Veins (lucky socket rolls) | 50 | 150 |
  | Foulborn Chance nodes | 10% additional item | 15% mutation chance |

  The full list, with both versions of each node, is in
  [Genesis327Values.cs](mods/genesis327/Server/Genesis327Values.cs).
- **More passive points.** Each sub-tree's total points is a setting. The defaults are 20 Equipment, 7 Currency,
  13 Unique and 3 Misc, the pre-3.29 numbers (3.29 cut Equipment from 20 to 16). Every quest and gift that already
  earns points earns proportionally more, so the extra points come in step with your progress.

- **3.27 tooltips.** The mod's client half replaces the client's passive table (`Data/PassiveSkills.datc64`) with a
  copy whose 52 Genesis Tree rows have their 3.27 stats, so the tree shows what the server applies, "+1 to Item Level"
  included. The copy is built from your own client by `tools/build-client-table.ps1`; this repository holds no game
  data. Every other row of the table stays byte for byte as it is.

## What it can't do

- **3.27's exact point totals aren't published anywhere I could find.** GGG's 3.28 notes say they were "generally
  reduced" in 3.28 without numbers, and RePoE doesn't export the point table. The defaults are the highest numbers
  documented; raise them in Waypoint if you remember more.
- **Nodes 3.29 removed don't come back**: grafts, weapon and quiver nodes, Martial Flesh, Growing Wombgift, Reflexive
  Contractions, Grasping Flesh and Graft Implant Chance. The 3.29 client has no place for them on the tree.

## Install

The node stats and point caps are private inside LocalExile's Breach module, so this needs a small patch to that module
(`core-patch/genesis-tree-hooks.patch`) that adds two hooks, `BreachGenesisTree.NodeStatsHook` and
`BreachGenesisTree.PointsHook`, with tests.

1. Close LocalExile. With git and the .NET 10 SDK installed, build and install the patched module:

   ```powershell
   & '.\core-patch\install-core-patches.ps1' -LocalExile D:\Games\LocalExile\LocalExile
   ```

   It builds LocalExile's own release commit with the patch and replaces
   `Modules\Core\Content\Breach\bin\breach.dll`, keeping the original in `Modules-original-<version>\Breach\`.
   `-Restore` takes the patch out again. **Run it again after every LocalExile update.**

   The script is the same in each of Pyrolyzed's mods that needs a change in LocalExile
   ([Stash Limits](https://github.com/Pyrolyzed/localexile-stash-limits),
   [Pack Scaling](https://github.com/Pyrolyzed/localexile-pack-scaling),
   [Experience Multiplier](https://github.com/Pyrolyzed/localexile-experience-multiplier)). It keeps the patch of every
   mod installed with it in `<LocalExile>\core-patches\` and builds with all of them, so installing one mod's patch
   never takes another's out; after an update one run builds everything they change.
2. Build the client half from your own client (the .NET 10 SDK again):

   ```powershell
   & '.\tools\build-client-table.ps1' -LocalExile D:\Games\LocalExile\LocalExile
   ```

   It writes `mods/genesis327/client-assets/Data/PassiveSkills.datc64`. **Run it again after a client update**, then
   reinstall.
3. Install `mods/genesis327` with Waypoint's "Install from folder". Waypoint asks you to confirm, because the mod
   replaces a stock client file. Without the client half (the client extender off, or the table not built) the mod
   still works; the tree just shows 3.29 numbers.
4. Start LocalExile. The Gateway log should say `loaded genesis327`. Re-enter an area for the new points to show.

Removing the mod puts the 3.29 values and caps back. Allocated nodes above a lower cap are kept, and the tree shows no
unspent points until you respec.

## Settings (Waypoint)

| Setting | Default | |
|---|---|---|
| 3.27 node values | on | Off keeps the 3.29 node values and only changes points. |
| Equipment points | 20 | 39 allocates every node. |
| Currency points | 7 | 11 allocates every node. |
| Unique points | 13 | 40 allocates every node. |
| Misc points | 3 | 8 allocates every node. |

## Regenerating the values

`data/` holds RePoE's Genesis Tree exports for 3.27.0.10 and 3.29.3.6
([repoe-fork](https://github.com/repoe-fork/repoe-fork.github.io)). `tools/generate-values.py` writes
`Genesis327Values.cs` and the client half's node list, `data/genesis-3.27-client.json`, from them, using LocalExile's `Stat.g.cs` for the stat ids:

```powershell
python tools/generate-values.py <LocalExile checkout>\src\GameServer.Gateway\Data\Stat.g.cs
```

## License

Public domain, under the [Unlicense](LICENSE), except `core-patch/*.patch`: they change LocalExile's source, so they
stay under LocalExile's GPL-2.0 license.
