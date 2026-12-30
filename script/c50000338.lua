--Gasmoxian Helper - Komodo Joe
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TOHAND)
 e:SetType(EFFECT_TYPE_QUICK_O)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetRange(LOCATION_MZONE)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCondition(function() return Duel.IsMainPhase() end)
 e:SetCountLimit(1,id)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e1=e:Clone()
 e1:SetRange(LOCATION_GRAVE)
 e1:SetCondition(aux.TRUE)
 e1:SetCost(Cost.SelfBanish)
 e1:SetTarget(s.btarget)
 c:RegisterEffect(e1)
end
s.listed_series={0x710,0x1710}
function s.filter(c)
 return c:IsSetCard(0x1710) and not c:IsCode(id) and c:IsMonster() and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,tp,0)
end
function s.bfilter(c)
 return c:IsSetCard(0x710) and c:IsMonster() and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup()) and c:IsAbleToHand()
end
function s.btarget(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE|LOCATION_GRAVE) and s.bfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.bfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,LOCATION_MZONE|LOCATION_GRAVE,1,e:GetHandler()) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local g=Duel.SelectTarget(tp,s.bfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,LOCATION_MZONE|LOCATION_GRAVE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
function s.operation(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc:IsRelateToEffect(e) then
  local p=tc:GetOwner()
  if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then Duel.ConfirmCards(1-p,tc) end
 end
end
