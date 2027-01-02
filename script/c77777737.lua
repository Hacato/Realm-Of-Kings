local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 N.whole(c)
 N.effect(c,EFFECT_TYPE_FIELD,EFFECT_SPSUMMON_PROC,LOCATION_HAND,nil,nil,nil,nil,function(e,tc)
  if not tc then return true end;local tp=tc:GetControler();return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsRitualMonster),tp,LOCATION_MZONE,0,1,nil)
 end)
 N.material(c,id,function(rc) N.immune(rc,TYPE_SPELL);N.standby(rc,EFFECT_UPDATE_DEFENSE) end)
end
