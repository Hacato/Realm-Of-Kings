--EN Neos Evolution
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
end
s.listed_series={SET_NEO_SPACIAN,SET_CHRYSALIS}
function s.chrys(c) return c:IsFaceup() and c:IsSetCard(SET_CHRYSALIS) end
function s.spfilter(c,e,tp,src)
 return c:IsSetCard(SET_NEO_SPACIAN) and src:ListsCode(c:GetCode()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.canrep(src,e,tp)
 return src:IsDestructable(e) and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil,e,tp,src)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.chrys,tp,LOCATION_MZONE,0,nil)
 if chk==0 then return #g>0 and g:IsExists(s.canrep,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,tp,LOCATION_MZONE)
 Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetMatchingGroup(s.chrys,tp,LOCATION_MZONE,0,nil)
 if #g==0 or Duel.Destroy(g,REASON_EFFECT)==0 then return end
 local dg=Duel.GetOperatedGroup():Filter(function(c,g) return g:IsContains(c) and c:IsReason(REASON_DESTROY) end,nil,g)
 local used=0
 local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
 if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=math.min(ft,1) end
 for src in aux.Next(dg) do
  if used>=ft then break end
  if Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil,e,tp,src) then
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
   local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,nil,e,tp,src):GetFirst()
   if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then used=used+1 end
  end
 end
 if used>0 then Duel.SpecialSummonComplete() end
end
