local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c) e:SetDescription(aux.Stringid(id,0)) e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1,id)
 e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
end
s.listed_names={CARD_POLYMERIZATION} s.listed_series={0x801}
function s.poly(c) return c:IsCode(CARD_POLYMERIZATION) end
function s.cf(c) return not s.poly(c) and c:IsAbleToGraveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.CheckLPCost(tp,500) and Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_HAND,0,1,nil) end
 local g=Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_HAND,0,1,1,nil) Duel.SendtoGrave(g,REASON_COST) Duel.PayLPCost(tp,500)
end
function s.th(c) return s.poly(c) and c:IsAbleToHand() end
function s.field(c) return c:IsSetCard(0x801) and c:IsType(TYPE_FIELD) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.th,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.op(e,tp)
 local g=Duel.SelectMatchingCard(tp,s.th,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end Duel.ConfirmCards(1-tp,g)
 if Duel.IsExistingMatchingCard(s.field,tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
 Duel.BreakEffect() local sg=Duel.SelectMatchingCard(tp,s.field,tp,LOCATION_GRAVE,0,1,1,nil)
 if #sg>0 then Duel.SendtoHand(sg,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,sg) end end
end
