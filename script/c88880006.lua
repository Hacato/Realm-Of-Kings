local s,id=GetID()
local CRE,OT=0x8df,0x993
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_REMOVE)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetRange(LOCATION_PZONE)
 e1:SetCountLimit(1)
 e1:SetCondition(function(e,tp,eg) return eg:IsExists(function(c) return c:IsFaceup() and c:IsSetCard(CRE) end,1,nil) end)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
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
 e4:SetType(EFFECT_TYPE_XMATERIAL|EFFECT_TYPE_FIELD)
 e4:SetCode(EFFECT_TO_GRAVE_REDIRECT)
 e4:SetRange(LOCATION_MZONE)
 e4:SetProperty(EFFECT_FLAG_SET_AVAILABLE|EFFECT_FLAG_IGNORE_RANGE|EFFECT_FLAG_IGNORE_IMMUNE)
 e4:SetTargetRange(LOCATION_ALL,LOCATION_ALL)
 e4:SetTarget(function(e,c) return c:GetOwner()~=e:GetHandlerPlayer() and Duel.IsPlayerCanRemove(e:GetHandlerPlayer(),c) end)
 e4:SetValue(LOCATION_REMOVED)
 c:RegisterEffect(e4)
end

function s.spfilter(c,e,tp) return c:IsSetCard(CRE) and c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.banfilter(c,xc,tp) return c:IsFaceup() and c:IsSetCard(CRE) and c:IsMonster() and c:IsCanBeXyzMaterial(xc,tp,REASON_EFFECT) end
function s.xfilter(c,tp) return s.crexyz(c) and Duel.IsExistingMatchingCard(s.banfilter,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,nil,c,tp) end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil,e,tp)) or Duel.IsExistingMatchingCard(s.xfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
end
function s.spop(e,tp)
 local sp=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil,e,tp)
 local at=Duel.IsExistingMatchingCard(s.xfilter,tp,LOCATION_MZONE,0,1,nil,tp)
 if not(sp or at) then return end
 local op=Duel.SelectEffect(tp,{sp,aux.Stringid(id,2)},{at,aux.Stringid(id,3)})
 if op==1 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  Duel.SpecialSummon(Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,nil,e,tp),0,tp,tp,false,false,POS_FACEUP)
 else
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTACH)
  local xc=Duel.SelectMatchingCard(tp,s.xfilter,tp,LOCATION_MZONE,0,1,1,nil,tp):GetFirst()
  Duel.Overlay(xc,Duel.SelectMatchingCard(tp,s.banfilter,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,1,nil,xc,tp))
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
