-- Anne, Prodigy of the Azurist
-- Original script by Lilac; shared alternate-art implementation
local s,id=GetID()
Duel.LoadScript("custompack_final.lua")
s.listed_series={CustomPackFinal.AZ}
function s.initial_effect(c) CustomPackFinal.anne(c) end
