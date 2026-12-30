--Ice Stone
local s,id=GetID()
function s.initial_effect(c)
 Ritual.AddProcEqualCode(c,6,nil,50000354)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetCategory(CATEGORY_TOHAND)
 e1:SetRange(LOCATION_GRAVE)
 e1:SetCountLimit(1,id)
 e1:SetCost(s.cost)
 e1:SetTarget(s.target)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
end
s.listed_names={50000354}
function s.rmfilter(c) return c:IsMonster() and c:IsAbleToRemoveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToHand() end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,tp,0)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SendtoHand(c,nil,REASON_EFFECT) end
end
