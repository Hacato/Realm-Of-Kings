local s,id=GetID()
local CRE,OT=0x8df,0x993
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 Duel.EnableGlobalFlag(GLOBALFLAG_DETACH_EVENT)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_DETACH_MATERIAL)
 e1:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e1:SetRange(LOCATION_PZONE)
 e1:SetCondition(s.detachcon)
 e1:SetTarget(s.detachtg)
 e1:SetOperation(s.detachop)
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
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetCode(EVENT_SUMMON_SUCCESS)
 e3:SetCountLimit(1,id)
 e3:SetCondition(s.sumcon)
 e3:SetCost(s.sumcost)
 e3:SetTarget(s.sumtg)
 e3:SetOperation(s.sumop)
 c:RegisterEffect(e3)
 local e4=e3:Clone()
 e4:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetType(EFFECT_TYPE_XMATERIAL|EFFECT_TYPE_TRIGGER_F)
 e5:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
 e5:SetCondition(s.atkcon)
 e5:SetOperation(s.atkop)
 c:RegisterEffect(e5)
end

function s.otxyz(c) return c:IsFaceup() and c:IsType(TYPE_XYZ) and (c:IsSetCard(OT) or c:IsSetCard(CRE)) end
function s.detachcon(e,tp,eg,ep,ev,re,r,rp)
 return (r&REASON_LOST_TARGET)==0 and eg:IsExists(s.otxyz,1,nil)
end
function s.detachtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.otxyz(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.otxyz,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTACH)
 Duel.SelectTarget(tp,s.otxyz,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.recfilter(c) return c:IsFaceup() and c:IsSetCard(CRE) and c:IsType(TYPE_PENDULUM) and c:IsAbleToDeck() end
function s.detachop(e,tp)
 local c,tc=e:GetHandler(),Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not tc or not tc:IsRelateToEffect(e) or not s.otxyz(tc) then return end
 Duel.Overlay(tc,c)
 if c:GetOverlayTarget()~=tc then return end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.recfilter),tp,LOCATION_GRAVE|LOCATION_EXTRA,0,nil)
 if #g>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK) Duel.SendtoDeck(g:Select(tp,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
end
function s.sumcon(e,tp) return not Duel.IsExistingMatchingCard(s.otxyz,tp,LOCATION_MZONE,0,1,nil) end
function s.matfilter(c,xc,tp)
 return c:IsFaceup() and (c:IsLocation(LOCATION_PZONE) or (c:IsLocation(LOCATION_MZONE) and c:IsSetCard(OT) and not c:IsType(TYPE_XYZ))) and c:IsCanBeXyzMaterial(xc,tp,REASON_EFFECT)
end
function s.xfilter(xc,e,tp,exc,extra)
 if not xc:IsType(TYPE_XYZ) or not (xc:IsSetCard(OT) or (xc:IsSetCard(CRE) and xc:IsRankBelow(4))) or not xc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) then return false end
 local g=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE|LOCATION_PZONE,0,exc,xc,tp)
 if extra then g:AddCard(extra) end
 return g:IsExists(function(mc) return Duel.GetLocationCountFromEx(tp,tp,mc,xc)>0 or (exc and Duel.GetLocationCountFromEx(tp,tp,Group.FromCards(mc,exc),xc)>0) end,1,nil)
end
function s.sumcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local canrelease=c:IsReleasable() and Duel.IsExistingMatchingCard(s.xfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c,nil)
 local canplace=Duel.GetFieldGroupCount(tp,LOCATION_PZONE,0)==1 and Duel.IsExistingMatchingCard(s.crepend,tp,LOCATION_PZONE,0,1,nil) and Duel.CheckPendulumZones(tp) and Duel.IsExistingMatchingCard(s.xfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c,c)
 if chk==0 then return canrelease or canplace end
 local op=Duel.SelectEffect(tp,{canrelease,aux.Stringid(id,2)},{canplace,aux.Stringid(id,3)})
 if op==1 then Duel.Release(c,REASON_COST) else Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end
end
function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.sumop(e,tp)
 local g=Duel.GetMatchingGroup(s.xfilter,tp,LOCATION_EXTRA,0,nil,e,tp,nil,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local xc=g:Select(tp,1,1,nil):GetFirst()
 local mg=Duel.GetMatchingGroup(function(mc) return s.matfilter(mc,xc,tp) and Duel.GetLocationCountFromEx(tp,tp,mc,xc)>0 end,tp,LOCATION_MZONE|LOCATION_PZONE,0,nil)
 if #mg==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
 mg=mg:Select(tp,1,1,nil)
 xc:SetMaterial(mg)
 Duel.Overlay(xc,mg)
 if Duel.SpecialSummon(xc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)>0 then xc:CompleteProcedure() end
end
function s.atkcon(e) return s.otxyz(e:GetHandler()) and e:GetHandler():GetBattleTarget()~=nil end
function s.atkop(e)
 local c=e:GetHandler() local bc=c:GetBattleTarget()
 if not bc or not bc:IsFaceup() then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(math.floor(bc:GetAttack()/2))
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE_CAL)
 c:RegisterEffect(e1)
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
