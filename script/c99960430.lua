-- BRS Teatime Torment
local s,id=GetID()
s.listed_series={0x996}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_DECKDES|CATEGORY_DAMAGE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(function(e,tp) return Duel.GetLP(tp)<Duel.GetLP(1-tp) end)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.filter(c)
 return c:IsSetCard(0x996) and c:IsSummonableCard()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsPlayerCanSpecialSummon(tp)
  and Duel.IsPlayerCanDiscardDeck(tp,1)
  and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,1)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,100)
end
function s.operation(e,tp)
 if not Duel.IsPlayerCanDiscardDeck(tp,1) then return end
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_DECK,0,nil)
 local seq,tc=-1,nil
 for c in aux.Next(g) do
  if c:GetSequence()>seq then seq=c:GetSequence();tc=c end
 end
 local dcount=Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)
 if dcount==0 then return end
 if not tc then Duel.ConfirmDecktop(tp,dcount);Duel.ShuffleDeck(tp);return end
 local n=dcount-seq
 Duel.ConfirmDecktop(tp,n)
 Duel.DisableShuffleCheck()
 local summoned=false
 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) then
  summoned=Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
 end
 local sent=0
 if n>1 then
  Duel.DiscardDeck(tp,n-1,REASON_EFFECT|REASON_EXCAVATE)
  sent=Duel.GetOperatedGroup():FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)
 end
 if summoned then Duel.SpecialSummonComplete() end
 if sent>0 then Duel.Damage(1-tp,100*sent,REASON_EFFECT) end
end
