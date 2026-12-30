local s,id=GetID()
local CRE,OT=0x8df,0x993
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_QUICK_O)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetRange(LOCATION_PZONE)
 e1:SetCountLimit(1,id)
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e1:SetCost(s.searchcost)
 e1:SetTarget(s.searchtg)
 e1:SetOperation(s.searchop)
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
 e4:SetType(EFFECT_TYPE_XMATERIAL|EFFECT_TYPE_IGNITION)
 e4:SetCountLimit(1)
 e4:SetCondition(s.same)
 e4:SetTarget(s.sp2tg)
 e4:SetOperation(s.sp2op)
 c:RegisterEffect(e4)
end

function s.handcost(c) return c:IsSetCard(CRE) and c:IsAbleToRemoveAsCost() end
function s.pcost(c) return c:IsFaceup() and c:IsSetCard(CRE) and c:IsType(TYPE_PENDULUM) and c:IsAbleToRemoveAsCost() end
function s.searchcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.handcost,tp,LOCATION_HAND,0,1,nil) and Duel.IsExistingMatchingCard(s.pcost,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,s.handcost,tp,LOCATION_HAND,0,1,1,nil)
 local spell=g:GetFirst():IsSpell()
 g:Merge(Duel.SelectMatchingCard(tp,s.pcost,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,1,nil))
 e:SetLabel(spell and 1 or 0)
 Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.searchfilter(c) return c:IsSetCard(CRE) and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand() end
function s.search2(c) return c:IsAbleToHand() and ((c:IsMonster() and not c:IsSetCard(CRE)) or (c:IsSpell() and c:IsSetCard(CRE))) end
function s.searchtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.searchfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.searchop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.searchfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,g)
 if e:GetLabel()==1 then
  Duel.BreakEffect() Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g2=Duel.SelectMatchingCard(tp,s.search2,tp,LOCATION_DECK,0,1,1,nil)
  if #g2>0 then Duel.SendtoHand(g2,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g2) end
 end
end
function s.same(e,tp)
 local l,r=Duel.GetFieldCard(tp,LOCATION_PZONE,0),Duel.GetFieldCard(tp,LOCATION_PZONE,1)
 return l and r and s.crepend(l) and s.crepend(r) and l:GetLeftScale()==r:GetRightScale()
end
function s.sp2filter(c,e,tp)
 return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsSetCard(CRE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and (not c:IsLocation(LOCATION_EXTRA) or Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
end
function s.sp2tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sp2filter,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE|LOCATION_EXTRA)
end
function s.sp2op(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 Duel.SpecialSummon(Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.sp2filter),tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,1,nil,e,tp),0,tp,tp,false,false,POS_FACEUP)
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
