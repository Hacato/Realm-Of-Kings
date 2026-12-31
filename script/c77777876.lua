local s,id=GetID()
Duel.LoadScript("glade.lua")
function s.initial_effect(c) Glade.Register(c,s,id) end
