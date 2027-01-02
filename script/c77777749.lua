local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 N.activation(c)
 local tg,op=N.search(N.card,LOCATION_DECK)
 N.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,LOCATION_SZONE,id,0,tg,op,function(e,tp,eg) return eg:IsExists(function(tc) return tc:IsSummonType(SUMMON_TYPE_RITUAL) and tc:IsControler(tp) end,1,nil) end,nil,CATEGORY_TOHAND|CATEGORY_SEARCH,EFFECT_FLAG_DELAY)
 local tg2,op2=N.search(function(tc) return N.rspell(tc) and (not tc:IsLocation(LOCATION_REMOVED) or tc:IsFaceup()) end,LOCATION_GRAVE|LOCATION_REMOVED)
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,id,1,tg2,op2,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  local f=function(tc) return N.mon(tc) and tc:IsDiscardable() end
  if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_HAND,0,2,nil) end
  Duel.DiscardHand(tp,f,2,2,REASON_COST|REASON_DISCARD)
 end,CATEGORY_TOHAND)
end
