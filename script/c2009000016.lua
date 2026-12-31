local s,id=GetID()
Duel.LoadScript("penguin_custom.lua")
local P=PenguinCustom
s.listed_series={P.SET}
function s.initial_effect(c)
 Synchro.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsAttribute,ATTRIBUTE_WATER),1,1,Synchro.NonTuner(nil),1,99);c:EnableReviveLimit()
 local f=function(tc) return tc:IsSetCard(P.SET) and tc:IsType(TYPE_CONTINUOUS) and tc:IsSpellTrap() and not tc:IsForbidden() end
 P.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK,0,1,nil) end
 end,function(e,tp)
  if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD);local tc=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil):GetFirst();if tc then Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) end
 end,nil,nil,nil,EFFECT_FLAG_DELAY)
 local sf=function(tc) return tc:IsSetCard(P.SET) and tc:IsSpellTrap() and tc:IsFaceup() and tc:IsAbleToGraveAsCost() end
 P.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(P.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp,POS_FACEUP) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
 end,function(e,tp)
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local tc=Duel.SelectMatchingCard(tp,P.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,POS_FACEUP):GetFirst()
  if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
   for _,code in ipairs({EFFECT_DISABLE,EFFECT_DISABLE_EFFECT}) do local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(code);ef:SetReset(P.RESET);tc:RegisterEffect(ef) end;Duel.SpecialSummonComplete()
  end
 end,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(sf,tp,LOCATION_ONFIELD,0,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE);Duel.SendtoGrave(Duel.SelectMatchingCard(tp,sf,tp,LOCATION_ONFIELD,0,1,1,nil),REASON_COST)
 end,CATEGORY_SPECIAL_SUMMON)
 local tg,op=P.target(function(tc) return tc:IsSpellTrap() and tc:IsAbleToHand() end,0,LOCATION_SZONE|LOCATION_FZONE|LOCATION_GRAVE,1,1,CATEGORY_TOHAND,P.bounce,HINTMSG_RTOHAND)
 P.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_FLIP,nil,nil,2,nil,tg,op,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET)
end
