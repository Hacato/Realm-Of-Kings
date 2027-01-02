-- ZLS zombie idol 3
local s,id=GetID()
Duel.LoadScript("rok-zls.lua")
function s.initial_effect(c)
 ROK_ZLS.idol_init(c,id,3)
end
