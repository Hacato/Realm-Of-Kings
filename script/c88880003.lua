local s,id=GetID()
local CRE,OT=0x8df,0x993
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
 e1:SetCode(EVENT_REMOVE)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetRange(LOCATION_PZONE)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_CHAIN)
 e1:SetCondition(s.bancon)
 e1:SetTarget(s.shuftg)
 e1:SetOperation(s.shufop)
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
 e4:SetType(EFFECT_TYPE_XMATERIAL)
 e4:SetCode(EFFECT_UPDATE_ATTACK)
 e4:SetValue(function(e,c) return 200*Duel.GetFieldGroupCount(c:GetControler(),LOCATION_REMOVED,0) end)
 c:RegisterEffect(e4)
end

function s.realban(c) return c:IsFaceup() and c:IsSetCard(CRE) end
function s.bancon(e,tp,eg) return eg:IsExists(s.realban,1,nil) end
function s.shuffilter(c) return s.realban(c) and c:IsAbleToDeck() end
function s.shuftg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
end
function s.shufop(e,tp)
 local g=Duel.GetMatchingGroup(s.shuffilter,tp,LOCATION_REMOVED,LOCATION_REMOVED,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 if Duel.SendtoDeck(g:Select(tp,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
 local hg=Duel.GetMatchingGroup(s.hascre,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 for tc in aux.Next(hg) do
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetValue(200)
  e1:SetReset(RESETS_STANDARD_PHASE_END)
  tc:RegisterEffect(e1)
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
