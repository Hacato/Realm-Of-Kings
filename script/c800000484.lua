--Astral Accord — Containment Directive
-- Original design: Astra Hacato; implementation: Maren Vale
local s,id=GetID()
local FC=0x1a4
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_REMOVE)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id)
 e:SetCondition(s.con)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCountLimit(1,id)
 e2:SetCondition(function(e,tp) return not s.con(e,tp) end)
 e2:SetCost(Cost.SelfBanish)
 e2:SetTarget(s.rectg)
 e2:SetOperation(s.recop)
 c:RegisterEffect(e2)
end
s.listed_series={0x1a04}
s.counter_list={FC}
function s.con(e,tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,0x1a04),tp,LOCATION_MZONE,0,1,nil) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,FC,2,REASON_COST) end
 Duel.RemoveCounter(tp,1,0,FC,2,REASON_COST)
end
function s.filter(c) return c:IsFaceup() and not c:IsType(TYPE_TOKEN) and c:IsAbleToRemove() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectTarget(tp,s.filter,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,1-tp,0)
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then aux.RemoveUntil(tc,POS_FACEUP,REASON_EFFECT,PHASE_END,id,e,tp,function(rg) for c in rg:Iter() do Duel.ReturnToField(c) end end) end
end
function s.th(c) return c:IsFaceup() and c:IsSetCard(0x1a04) and c:IsLevelBelow(4) and c:IsAbleToHand() end
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_REMOVED) and s.th(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.th,tp,LOCATION_REMOVED,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectTarget(tp,s.th,tp,LOCATION_REMOVED,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,tp,0)
end
function s.recop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) then Duel.SendtoHand(tc,nil,REASON_EFFECT) end
end
