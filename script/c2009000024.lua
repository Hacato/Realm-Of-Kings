local s,id=GetID()
Duel.LoadScript("biome.lua")
local B=BiomeCustom
s.listed_series={B.SET}
function s.initial_effect(c)
 local f=function(tc) return B.mon(tc) and tc:IsType(TYPE_PENDULUM) and not tc:IsForbidden() end
 local function free(tp) return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
 local e=B.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,0,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return free(tp) and Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK,0,1,nil) end
 end,function(e,tp) if not c:IsRelateToEffect(e) or not free(tp) then return end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD);local tc=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil):GetFirst();if tc then Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end end);e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 local e2=Effect.CreateEffect(c);e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS);e2:SetCode(EVENT_CHAIN_SOLVING);e2:SetRange(LOCATION_SZONE);e2:SetCountLimit(1);e2:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp and re:IsActiveType(TYPE_SPELL|TYPE_TRAP) and Duel.IsChainDisablable(ev) and Duel.IsExistingMatchingCard(aux.FaceupFilter(B.mon),tp,LOCATION_MZONE,0,1,nil) end);e2:SetOperation(function(e,tp,eg,ep,ev,re) local tc=re:GetHandler();if Duel.NegateEffect(ev) and tc:IsRelateToEffect(re) then Duel.Destroy(tc,REASON_EFFECT) end end);c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c);e3:SetType(EFFECT_TYPE_FIELD);e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT);e3:SetRange(LOCATION_SZONE);e3:SetTargetRange(LOCATION_MZONE,0);e3:SetTarget(aux.TargetBoolFunction(Card.IsRace,RACE_PLANT));e3:SetValue(1);c:RegisterEffect(e3)
end
