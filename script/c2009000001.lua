local s,id=GetID()
Duel.LoadScript("custompack_final.lua")
local F=CustomPackFinal
s.listed_series={F.MAG,0xf8,0x10f8}
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_INDESTRUCTABLE_EFFECT);e:SetRange(LOCATION_PZONE);e:SetTargetRange(LOCATION_SZONE,0);e:SetTarget(function(e,tc) return tc:IsLocation(LOCATION_PZONE) and tc:IsType(TYPE_PENDULUM) end);e:SetValue(1);c:RegisterEffect(e)
 local f=function(tc) return tc:IsType(TYPE_PENDULUM) and tc:IsAbleToDeckAsCost() end
 F.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,0,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end;Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND)
 end,function(e,tp) if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end end,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_HAND,0,1,c) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK);local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_HAND,0,1,1,c);Duel.SendtoExtraP(g,tp,REASON_COST)
 end,CATEGORY_SPECIAL_SUMMON)
 local tg,op=F.search(function(tc) return F.dark(tc) and F.level47(tc) and tc:IsType(TYPE_PENDULUM) and tc:IsAbleToHand() end)
 local e2=F.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SUMMON_SUCCESS,nil,1,nil,tg,op,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_DELAY)
 local e3=e2:Clone();e3:SetCode(EVENT_SPSUMMON_SUCCESS);e3:SetCondition(function() return c:IsSummonLocation(LOCATION_HAND) end);c:RegisterEffect(e3)
end
