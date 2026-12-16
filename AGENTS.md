# Rapper Tycoon
- Develop on Staging via default.project.json. Preserve plot IDs, paid entitlements, profile keys, existing prices and income. Publish production only on explicit request.
- Keep residence changes local to claimed plots. See ART_BIBLE.md. Use the four approved 16 Dec residence boards for silhouette and scale. Compare renders before accepting assets.
- Author furniture and architecture with headless Blender and bpy. Keep editable sources, bevels, normals, UVs and shared PBR maps. Use independent functional meshes, simple anchored proxies, few lights and client-only temporary effects.
- Run tools/residence/generate_assets.py from project root. Retain the content cache. Rebuild only changed or failed assets and dependent renders. Verify real output, bounds, triangle budgets, clearance and import. Never invent asset IDs.
- Read relevant files once, batch independent checks, keep chat concise. Maintain ASSET_MANIFEST.json, ART_BIBLE.md and IMPLEMENTATION_STATUS.md with results and outstanding checks. Distinguish offline tests, Blender renders and actual Studio validation.
