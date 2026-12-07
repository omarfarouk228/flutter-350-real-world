{{flutter_js}}
{{flutter_build_config}}

// Wasm est activé par défaut sur Chrome et Edge (blink).
// Safari (webkit) et Firefox (gecko) demandent un opt-in explicite.
_flutter.loader.load({
  config: {
    wasmAllowList: {
      blink: true,
      webkit: true,
      gecko: true,
    },
  },
});
