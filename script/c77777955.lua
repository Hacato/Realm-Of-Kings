local s,id=GetID()
Duel.LoadScript("mechanoclast.lua")
function s.initial_effect(c) Mechanoclast.Register(c,s,id) end
