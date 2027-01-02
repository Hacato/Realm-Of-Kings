local s,id=GetID()
Duel.LoadScript("dragoscendent.lua")
function s.initial_effect(c) Dragoscendent.Register(c,s,id) end
