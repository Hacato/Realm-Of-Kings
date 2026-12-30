--Water Slicer
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id)
 e:SetCondition(s.condition)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_TOHAND)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e1:SetRange(LOCATION_GRAVE)
 e1:SetCode(EVENT_TO_GRAVE)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
 e1:SetCountLimit(1,{id,1})
 e1:SetCondition(s.gycon)
 e1:SetCost(Cost.SelfBanish)
 e1:SetTarget(s.gytg)
 e1:SetOperation(s.gyop)
 c:RegisterEffect(e1)
end
function s.filter(c) return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WATER) and c:IsType(TYPE_LINK) end
function s.condition(e,tp) return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,0,1,nil) end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
 if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,2,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
function s.operation(e,tp)
 local g=Duel.GetTargetCards(e)
 if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
function s.gyfilter(c,tp)
 return c:IsLocation(LOCATION_GRAVE) and c:IsControler(tp) and c:IsAttribute(ATTRIBUTE_WATER) and c:IsType(TYPE_LINK)
end
function s.gycon(e,tp,eg,ep,ev,re,r,rp)
 return Duel.IsTurnPlayer(1-tp) and eg:IsExists(s.gyfilter,1,nil,tp)
end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsOnField() and chkc:IsAbleToHand() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
function s.gyop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc:IsRelateToEffect(e) then Duel.SendtoHand(tc,nil,REASON_EFFECT) end
end
