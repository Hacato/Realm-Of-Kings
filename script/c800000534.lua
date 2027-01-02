local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c) e:SetDescription(aux.Stringid(id,0)) e:SetCategory(CATEGORY_DECKDES|CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1,id)
 e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
end
s.listed_series={0x801} s.listed_names={800000535}
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.CheckLPCost(tp,500) end Duel.PayLPCost(tp,500) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1) end Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,1) end
function s.hit(c) return c:IsLocation(LOCATION_GRAVE) and c:IsRace(RACE_WYRM) and c:IsMonster() end
function s.th(c) return (c:IsCode(800000535) or (c:IsSetCard(0x801) and c:IsMonster() and c:IsLevel(8))) and c:IsAbleToHand() end
function s.op(e,tp)
 if not Duel.IsPlayerCanDiscardDeck(tp,1) then return end
 if Duel.DiscardDeck(tp,1,REASON_EFFECT)>0 and Duel.GetOperatedGroup():IsExists(s.hit,1,nil)
 and Duel.IsExistingMatchingCard(s.th,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
 Duel.BreakEffect() local g=Duel.SelectMatchingCard(tp,s.th,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
 end
end
