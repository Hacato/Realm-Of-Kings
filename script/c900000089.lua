--Neo-Spacian Neos
local s,id=GetID()
function s.initial_effect(c)
 --The CDB alias establishes the always-treated-as name and copy limit.
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_HAND)
 e1:SetCountLimit(1,id)
 e1:SetCost(Cost.SelfDiscard)
 e1:SetTarget(s.thtg)
 e1:SetOperation(s.thop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(Cost.SelfBanish)
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
end
s.listed_names={CARD_NEOS,42015635}
s.listed_series={SET_CHRYSALIS,SET_NEO_SPACIAN}
function s.mentions(c)
 return c:ListsCode(CARD_NEOS,42015635) or c:ListsArchetype(SET_CHRYSALIS,SET_NEO_SPACIAN) or c:ListsCodeWithArchetype(SET_CHRYSALIS,SET_NEO_SPACIAN)
 -- The following existing custom cards explicitly mention one of the categories in their printed descriptions.
 or c:IsOriginalCode(900000057,900000058,900000059,900000060,900000061,900000062,900000063,900000064,900000065,900000066,900000067,900000068,900000088,900000089,900000090)
end
function s.thfilter(c) return c:IsAbleToHand() and s.mentions(c) end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,2,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.spfilter(c,e,tp)
 return c:IsType(TYPE_FUSION) and (c:ListsCode(CARD_NEOS) or c:IsOriginalCode(900000058,900000066)) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE|LOCATION_REMOVED)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp)
 local tc=g:GetFirst()
 if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_DISABLE)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e1)
  local e2=e1:Clone()
  e2:SetCode(EFFECT_DISABLE_EFFECT)
  tc:RegisterEffect(e2)
  Duel.SpecialSummonComplete()
 end
end
