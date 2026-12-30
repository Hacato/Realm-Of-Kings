--Dragon Slayer's Rebirth
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
s.listed_series={0x705}
function s.filter(c)
 return c:IsSetCard(0x705) and c:IsLinkMonster() and c:IsAbleToExtra()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,tp,LOCATION_GRAVE)
 Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_GRAVE)
end
function s.spfilter(c,e,tp) return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) end
function s.operation(e,tp)
 local tc=Duel.GetFirstTarget()
 local c=e:GetHandler()
 if not tc:IsRelateToEffect(e) or Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
 if not tc:IsLocation(LOCATION_EXTRA) or Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then return end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
 local check=function(g) return g:GetClassCount(Card.GetRace)==1 end
 if not aux.SelectUnselectGroup(g,e,tp,2,2,check,0) or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.BreakEffect()
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,check,1,tp,HINTMSG_SPSUMMON)
 for sc in sg:Iter() do
  if Duel.SpecialSummonStep(sc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
   local e1=Effect.CreateEffect(c)
   e1:SetType(EFFECT_TYPE_SINGLE)
   e1:SetCode(EFFECT_DISABLE)
   e1:SetReset(RESET_EVENT|RESETS_STANDARD)
   sc:RegisterEffect(e1,true)
   local e2=e1:Clone()
   e2:SetCode(EFFECT_DISABLE_EFFECT)
   sc:RegisterEffect(e2,true)
  end
 end
 Duel.SpecialSummonComplete()
end
