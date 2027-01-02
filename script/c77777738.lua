local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 local tg,op=N.search(function(tc) return N.card(tc) and tc:IsSpell() and (not tc:IsLocation(LOCATION_REMOVED) or tc:IsFaceup()) end,LOCATION_GRAVE|LOCATION_REMOVED)
 N.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_REMOVE,nil,nil,nil,tg,op,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_DELAY)
 N.material(c,id,function(rc)
  local e=N.single(rc,EFFECT_DIRECT_ATTACK,1);e:SetProperty(EFFECT_FLAG_SINGLE_RANGE);e:SetRange(LOCATION_MZONE);e:SetCondition(function(e) return Duel.GetFieldGroupCount(1-e:GetHandlerPlayer(),LOCATION_MZONE,0)>=5 end)
  local tg,op=N.search(N.cont,LOCATION_DECK|LOCATION_GRAVE)
  N.grant(rc,EFFECT_TYPE_IGNITION,nil,nil,tg,op,function(e,tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(N.rit),tp,LOCATION_MZONE,0,3,nil) end,id,1,nil,CATEGORY_TOHAND)
 end)
end
