local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c) e:SetDescription(aux.Stringid(id,0)) e:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_TOHAND)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1,id)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
end
s.listed_names={800000535}
function s.cfilter(c) return c:IsRace(RACE_WYRM) and not c:IsType(TYPE_EXTRA) and c:IsAbleToDeckAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
 local tc=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 local opt=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
 Duel.SendtoDeck(tc,nil,opt==0 and SEQ_DECKTOP or SEQ_DECKBOTTOM,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFaceup() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil) end
 Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.thfilter(c) return (c:IsCode(800000535) or (c:IsRace(RACE_WYRM) and c:IsType(TYPE_NORMAL)) or (c:IsMonster() and c:IsSetCard(0x1801))) and c:IsAbleToHand() end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local e1=Effect.CreateEffect(e:GetHandler()) e1:SetType(EFFECT_TYPE_SINGLE) e1:SetCode(EFFECT_UPDATE_ATTACK) e1:SetValue(100)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) tc:RegisterEffect(e1)
 if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
 Duel.BreakEffect() local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
 end
end
