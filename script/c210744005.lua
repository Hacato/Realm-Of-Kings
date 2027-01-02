--Guardian Shield
local s,id=GetID()
s.listed_series={SET_GUARDIAN}
function s.initial_effect(c)
 aux.AddEquipProcedure(c,nil,aux.FilterBoolFunction(Card.IsSetCard,SET_GUARDIAN))
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_EQUIP) e:SetCode(EFFECT_UPDATE_DEFENSE) e:SetValue(300)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e2:SetCode(EVENT_CHAIN_SOLVING)
 e2:SetRange(LOCATION_SZONE) e2:SetCondition(s.negcon) e2:SetOperation(s.negop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_IGNITION) e3:SetRange(LOCATION_SZONE) e3:SetCountLimit(1)
 e3:SetCost(s.nmcost) e3:SetOperation(s.nmop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e4:SetCode(EFFECT_DESTROY_REPLACE)
 e4:SetRange(LOCATION_SZONE) e4:SetTarget(s.reptg) e4:SetValue(s.repval) e4:SetOperation(s.repop)
 c:RegisterEffect(e4)
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler();local ec=c:GetEquipTarget()
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 return ec and c:GetFlagEffect(id)==0 and rp==1-tp and re:IsHasProperty(EFFECT_FLAG_CARD_TARGET)
  and g and g:IsContains(ec) and Duel.IsChainDisablable(ev)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 c:RegisterFlagEffect(id,RESETS_STANDARD_PHASE_END,0,1)
 if Duel.NegateEffect(ev) and re:GetHandler():IsRelateToEffect(re) then Duel.Destroy(re:GetHandler(),REASON_EFFECT) end
end
function s.nmfilter(c) return c:IsEquipSpell() and c:IsAbleToGraveAsCost() end
function s.nmcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.nmfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.nmfilter,tp,LOCATION_DECK,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST)
 e:SetLabel(g:GetFirst():GetCode())
end
function s.nmop(e,tp)
 local c=e:GetHandler();local code=e:GetLabel()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or code==0 then return end
 local x=Effect.CreateEffect(c)
 x:SetType(EFFECT_TYPE_SINGLE) x:SetCode(EFFECT_CHANGE_CODE) x:SetValue(code)
 x:SetProperty(EFFECT_FLAG_CANNOT_DISABLE) x:SetReset(RESETS_STANDARD_PHASE_END)
 c:RegisterEffect(x)
end
function s.repfilter(c,tp)
 return c:IsFaceup() and c:IsSetCard(SET_GUARDIAN) and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp)
  and not c:IsReason(REASON_REPLACE) and c:IsReason(REASON_EFFECT|REASON_BATTLE)
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsFaceup() and e:GetHandler():IsAbleToGraveAsCost() and eg:IsExists(s.repfilter,1,nil,tp) end
 return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
function s.repval(e,c) return s.repfilter(c,e:GetHandlerPlayer()) end
function s.repop(e) Duel.SendtoGrave(e:GetHandler(),REASON_EFFECT) end
