local s,id=GetID()
local CRE,OT=0x8df,0x993
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_PZONE)
 e1:SetCountLimit(1)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e1:SetCategory(CATEGORY_DRAW)
 e1:SetCost(s.bcost)
 e1:SetTarget(s.drawtg)
 e1:SetOperation(s.drawop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_PZONE)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCountLimit(1)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetTarget(s.scaletg)
 e2:SetOperation(s.scaleop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_MZONE)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetTarget(s.bouncetg)
 e3:SetOperation(s.bounceop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_XMATERIAL|EFFECT_TYPE_TRIGGER_O)
 e4:SetCode(EVENT_BATTLE_DESTROYING)
 e4:SetCountLimit(1)
 e4:SetCategory(CATEGORY_TOHAND|CATEGORY_REMOVE)
 e4:SetCondition(aux.bdocon)
 e4:SetTarget(s.rectg)
 e4:SetOperation(s.recop)
 c:RegisterEffect(e4)
end

function s.bcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemoveAsCost,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 Duel.Remove(Duel.SelectMatchingCard(tp,Card.IsAbleToRemoveAsCost,tp,LOCATION_GRAVE,0,1,1,nil),POS_FACEUP,REASON_COST)
end
function s.drawfilter(c,tp) return (s.crexyz(c) or s.hascre(c)) and c:GetOverlayCount()>=2 and Duel.IsPlayerCanDraw(tp,math.floor(c:GetOverlayCount()/2)) end
function s.drawtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.drawfilter(chkc,tp) end
 if chk==0 then return Duel.IsExistingTarget(s.drawfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 local g=Duel.SelectTarget(tp,s.drawfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,tp)
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,math.floor(g:GetFirst():GetOverlayCount()/2))
end
function s.drawop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then Duel.Draw(tp,math.floor(tc:GetOverlayCount()/2),REASON_EFFECT) end
end
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.recop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(Card.IsAbleToHand),tp,LOCATION_GRAVE,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 or not g:GetFirst():IsLocation(LOCATION_HAND) then return end
 Duel.ConfirmCards(1-tp,g)
 if Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
  Duel.BreakEffect() Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
  Duel.Remove(Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,nil),POS_FACEUP,REASON_EFFECT)
 end
end

function s.crepend(c) return c:IsFaceup() and c:IsSetCard(CRE) and c:IsType(TYPE_PENDULUM) end
function s.crexyz(c) return c:IsFaceup() and c:IsSetCard(CRE) and c:IsType(TYPE_XYZ) end
function s.hascre(c) return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:GetOverlayGroup():IsExists(Card.IsSetCard,1,nil,CRE) end
function s.scaletg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return chkc~=c and chkc:IsLocation(LOCATION_PZONE) and chkc:IsFaceup() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_PZONE,LOCATION_PZONE,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_PZONE,LOCATION_PZONE,1,1,c)
end
function s.scaleop(e,tp)
 local c,tc=e:GetHandler(),Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_PZONE) or not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local scale=tc==Duel.GetFieldCard(tc:GetControler(),LOCATION_PZONE,0) and tc:GetLeftScale() or tc:GetRightScale()
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CHANGE_LSCALE)
 e1:SetValue(scale)
 e1:SetReset(RESETS_STANDARD_PHASE_END)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_CHANGE_RSCALE)
 c:RegisterEffect(e2)
end
function s.bouncefilter(c) return s.crepend(c) and c:IsAbleToHand() end
function s.attachfilter(c,mc,tp) return s.crexyz(c) and mc:IsCanBeXyzMaterial(c,tp,REASON_EFFECT) end
function s.bouncetg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_PZONE) and s.bouncefilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.bouncefilter,tp,LOCATION_PZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 Duel.SelectTarget(tp,s.bouncefilter,tp,LOCATION_PZONE,0,1,1,nil)
end
function s.bounceop(e,tp)
 local tc,c=Duel.GetFirstTarget(),e:GetHandler()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_HAND) then return end
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local place=Duel.CheckPendulumZones(tp)
 local attach=Duel.IsExistingMatchingCard(s.attachfilter,tp,LOCATION_MZONE,0,1,nil,c,tp)
 if not (place or attach) or not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
 Duel.BreakEffect()
 local op=Duel.SelectEffect(tp,{place,aux.Stringid(id,2)},{attach,aux.Stringid(id,3)})
 if op==1 then Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
 else
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTACH)
  local g=Duel.SelectMatchingCard(tp,s.attachfilter,tp,LOCATION_MZONE,0,1,1,nil,c,tp)
  if #g>0 then Duel.Overlay(g:GetFirst(),c) end
 end
end
