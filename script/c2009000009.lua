local s,id=GetID()
Duel.LoadScript("penguin_custom.lua")
local P=PenguinCustom
s.listed_series={P.SET}
function s.initial_effect(c) P.cont(c,id,false) end
