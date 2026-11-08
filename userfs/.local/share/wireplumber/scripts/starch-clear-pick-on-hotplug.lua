-- A manual default-sink pick outranks priority.session by 30000, so without
-- this an old pick would keep HDMI from ever taking over. Clearing it whenever
-- a device sink appears or disappears hands the choice back to priority.

SimpleEventHook {
  name = "starch/clear-pick-on-hotplug",
  interests = {
    EventInterest {
      Constraint { "event.type", "c", "session-item-added", "session-item-removed" },
      Constraint { "event.session-item.interface", "=", "linkable" },
      Constraint { "media.class", "=", "Audio/Sink" },
      Constraint { "device.id", "+" },
    },
  },
  execute = function (event)
    local source = event:get_source ()
    local om = source:call ("get-object-manager", "metadata")
    local metadata = om:lookup { Constraint { "metadata.name", "=", "default" } }
    if metadata and metadata:find (0, "default.configured.audio.sink") then
      metadata:set (0, "default.configured.audio.sink", nil, nil)
    end
  end
}:register ()
