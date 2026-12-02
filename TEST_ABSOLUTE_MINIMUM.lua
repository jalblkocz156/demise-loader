-- Absolute minimum - does nothing
if not shared then
	shared = {}
end

if shared.test then
	return
end

shared.test = true

-- Script loaded successfully
-- Does nothing else
