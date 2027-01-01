--Demolition Survey
--Rush Duel source 160208053, TCG adaptation
local s,id=GetID()
local DEM=0x801
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DECKDES+CATEGORY_TOHAND+CATEGORY_SEARCH)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_names={800000535}
s.listed_series={DEM}
function s.count(tp) return math.min(3,Duel.GetMatchingGroupCount(aux.FaceupFilter(Card.IsRace,RACE_WYRM),tp,LOCATION_MZONE,0,nil)) end
function s.filter(c) return (c:IsCode(800000535) or (c:IsSetCard(DEM) and c:IsType(TYPE_FIELD))) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local n=s.count(tp)
 if chk==0 then return n>0 and Duel.IsPlayerCanDiscardDeck(tp,n) end
 Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,n)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.op(e,tp)
 local n=s.count(tp)
 if n==0 or not Duel.IsPlayerCanDiscardDeck(tp,n) then return end
 Duel.DiscardDeck(tp,n,REASON_EFFECT)
 if Duel.GetOperatedGroup():FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)~=n then return end
 if Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.filter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
  if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
 end
end
