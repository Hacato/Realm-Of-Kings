-- Tatsugiri Emergency Dive
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_DISABLE)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_CHAINING)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetCondition(s.condition)
 e1:SetCost(s.cost)
 e1:SetTarget(s.target)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
end
function s.eqfilter(c,tp,tc)
 return c:IsControler(tp) and c:IsSetCard(0x24A2) and c:IsOriginalType(TYPE_MONSTER)
  and c:GetEquipTarget()==tc and c:IsAbleToGraveAsCost()
end
function s.dondozo(ev,tp)
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 if not g or #g~=1 then return nil end
 local tc=g:GetFirst()
 if not tc or not tc:IsFaceup() or not tc:IsControler(tp) or not tc:IsLocation(LOCATION_MZONE) or not tc:IsSetCard(0x14A2) then return nil end
 return tc
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
 return rp==1-tp and re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) and Duel.IsChainDisablable(ev) and s.dondozo(ev,tp)~=nil
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local tc=s.dondozo(ev,tp)
 if chk==0 then return tc~=nil and tc:GetEquipGroup():IsExists(s.eqfilter,1,nil,tp,tc) end
 local g=tc:GetEquipGroup():Filter(s.eqfilter,nil,tp,tc)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local sg=g:Select(tp,1,1,nil)
 Duel.SendtoGrave(sg,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 Duel.NegateEffect(ev)
end
