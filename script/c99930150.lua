-- Original card design by XyLeS09, OTNN 2021
local s,id=GetID()
Duel.LoadScript("otnn_2021.lua")
s.listed_series={OTNN2021.SET};s.listed_names={99930020}
function s.initial_effect(c) OTNN2021.pilot(c,id,99930020,2) end
