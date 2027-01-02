--CREATION-Eyes Dimensional Dragon
local s,id=GetID()
local SET=0x8df
function s.initial_effect(c)
 Xyz.AddProcedure(c,nil,10,2)
 c:EnableReviveLimit()
 Pendulum.AddProcedure(c,false)
 local e0=Effect.CreateEffect(c)
 e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e0:SetType(EFFECT_TYPE_FIELD)
 e0:SetCode(EFFECT_SPSUMMON_PROC)
 e0:SetRange(LOCATION_EXTRA)
 e0:SetCondition(s.xyzcon)
 e0:SetOperation(s.xyzop)
 e0:SetValue(SUMMON_TYPE_XYZ)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
 e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetCountLimit(1,id)
 e1:SetCondition(s.addcon)
 e1:SetTarget(s.addtg)
 e1:SetOperation(s.addop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_ATKCHANGE)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCost(s.spcost)
 e2:SetTarget(s.spetg)
 e2:SetOperation(s.speop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EFFECT_DESTROY_REPLACE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetTarget(s.reptg)
 e3:SetOperation(s.repop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE+CATEGORY_TOHAND)
 e4:SetType(EFFECT_TYPE_IGNITION)
 e4:SetRange(LOCATION_PZONE)
 e4:SetCountLimit(1,{id,1})
 e4:SetCost(s.pspco)
 e4:SetTarget(s.psptg)
 e4:SetOperation(s.pspop)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e5:SetType(EFFECT_TYPE_IGNITION)
 e5:SetRange(LOCATION_PZONE)
 e5:SetCountLimit(1)
 e5:SetTarget(s.pentg)
 e5:SetOperation(s.penop)
 c:RegisterEffect(e5)
end
s.pendulum_level=10
function s.ovfilter(c)
 return c:IsType(TYPE_PENDULUM) and c:IsFaceup() and c:GetScale()==10
end
function s.xyzcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return not c:IsFaceup() and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
  and Duel.GetMatchingGroupCount(s.ovfilter,tp,LOCATION_PZONE,0,nil)==2
end
function s.xyzop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.GetMatchingGroup(s.ovfilter,tp,LOCATION_PZONE,0,nil)
 if #g~=2 then return end
 c:SetMaterial(g)
 Duel.Overlay(c,g)
 c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD&~RESET_TOFIELD,0,1)
end
function s.filter(c)
 return c:IsSetCard(SET) and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand()
end
function s.addcon(e)
 local c=e:GetHandler()
 return c:IsXyzSummoned() and c:GetFlagEffect(id)>0
end
function s.addtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,2,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
end
function s.addop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,2,2,nil)
 if #g==2 then Duel.SendtoHand(g,nil,REASON_EFFECT); Duel.ConfirmCards(1-tp,g) end
end
function s.spefil(c,code)
 return c:IsType(TYPE_SPELL) and c:IsAbleToHand() and not c:IsCode(code)
end
function s.costfilter(c,tp)
 return c:IsType(TYPE_SPELL) and c:IsAbleToDeckAsCost() and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
  and Duel.IsExistingMatchingCard(s.spefil,tp,LOCATION_DECK,0,1,nil,c:GetCode())
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) and Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,tp) end
 c:RemoveOverlayCard(tp,1,1,REASON_COST)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local tc=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,tp):GetFirst()
 e:SetLabel(tc:GetCode())
 Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.spetg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.speop(e,tp)
 local c=e:GetHandler()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local tc=Duel.SelectMatchingCard(tp,s.spefil,tp,LOCATION_DECK,0,1,1,nil,e:GetLabel()):GetFirst()
 if not tc then return end
 local code=tc:GetCode()
 if Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_HAND) then return end
 Duel.ConfirmCards(1-tp,tc)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
 e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_RANGE+EFFECT_FLAG_IGNORE_IMMUNE)
 e1:SetTarget(function(_,tc) return tc:IsCode(code) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 e1:SetValue(LOCATION_REMOVED)
 Duel.RegisterEffect(e1,tp)
 if c:IsRelateToEffect(e) and c:IsFaceup() then
  local e2=Effect.CreateEffect(c)
  e2:SetType(EFFECT_TYPE_SINGLE)
  e2:SetCode(EFFECT_UPDATE_ATTACK)
  e2:SetValue(Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)*100)
  e2:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  c:RegisterEffect(e2)
 end
end
function s.repfilter(c)
 return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsDestructable()
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,LOCATION_PZONE)
 if chk==0 then return c:IsReason(REASON_BATTLE|REASON_EFFECT) and not c:IsReason(REASON_REPLACE) and #g>0 and g:FilterCount(s.repfilter,nil)==#g end
 return Duel.SelectEffectYesNo(tp,c,96)
end
function s.repop(e,tp)
 local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,LOCATION_PZONE)
 local sum=g:GetSum(Card.GetScale)
 local ct=#g
 if ct==0 then return end
 Duel.Destroy(g,REASON_EFFECT|REASON_REPLACE)
 -- Nested destruction replacement may return zero even after the cards have moved.
 if g:FilterCount(function(tc) return not tc:IsLocation(LOCATION_PZONE) and tc:IsReason(REASON_DESTROY) end,nil)~=ct then return end
 Duel.Recover(tp,sum*300,REASON_EFFECT)
 Duel.MoveToField(e:GetHandler(),tp,tp,LOCATION_PZONE,POS_FACEUP,true)
end
function s.cfilter(c)
 return c:IsType(TYPE_SPELL) and c:IsSetCard(SET) and c:IsDiscardable()
end
function s.bfilter(c)
 return c:IsType(TYPE_SPELL) and c:IsSetCard(SET) and c:IsAbleToRemoveAsCost()
end
function s.pspco(e,tp,eg,ep,ev,re,r,rp,chk)
 local hand=Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil)
 local gy=Duel.IsExistingMatchingCard(s.bfilter,tp,LOCATION_GRAVE,0,1,nil)
 if chk==0 then return hand or gy end
 if gy and (not hand or Duel.SelectYesNo(tp,aux.Stringid(id,7))) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
  Duel.Remove(Duel.SelectMatchingCard(tp,s.bfilter,tp,LOCATION_GRAVE,0,1,1,nil),POS_FACEUP,REASON_COST)
  e:SetLabel(1)
 else
  Duel.DiscardHand(tp,s.cfilter,1,1,REASON_COST|REASON_DISCARD)
  e:SetLabel(0)
 end
end
function s.pspfil(c,e,tp)
 return c:IsType(TYPE_PENDULUM) and c:IsSetCard(SET) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.spefilter(c,generic)
 return c:IsType(TYPE_SPELL) and c:IsAbleToHand() and (generic or c:IsSetCard(SET))
end
function s.ovfilt(c)
 return c:IsType(TYPE_XYZ) and c:GetOverlayGroup():IsExists(Card.IsSetCard,1,nil,SET)
end
function s.psptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.pspfil,tp,LOCATION_PZONE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_PZONE)
end
function s.pspop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.pspfil,tp,LOCATION_PZONE,0,1,1,nil,e,tp):GetFirst()
 if not tc or Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 or e:GetLabel()~=1 then return end
 local generic=Duel.IsExistingMatchingCard(s.ovfilt,tp,LOCATION_MZONE,0,1,nil)
 local loc=generic and LOCATION_DECK|LOCATION_GRAVE or LOCATION_DECK
 if Duel.IsExistingMatchingCard(s.spefilter,tp,loc,0,1,nil,generic) and Duel.SelectYesNo(tp,aux.Stringid(id,5)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,s.spefilter,tp,loc,0,1,1,nil,generic)
  if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
 end
end
function s.penfilter(c)
 return c:IsFaceup() and c:IsType(TYPE_PENDULUM)
end
function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return chkc~=c and chkc:IsLocation(LOCATION_PZONE) and s.penfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.penfilter,tp,LOCATION_PZONE,LOCATION_PZONE,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.penfilter,tp,LOCATION_PZONE,LOCATION_PZONE,1,1,c)
end
function s.penop(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsLocation(LOCATION_PZONE) then return end
 local scl=tc:GetScale()
 for _,f in ipairs({EFFECT_CHANGE_LSCALE,EFFECT_CHANGE_RSCALE}) do
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_FIELD)
  e1:SetCode(f)
  e1:SetTargetRange(LOCATION_PZONE,LOCATION_PZONE)
  e1:SetReset(RESET_PHASE|PHASE_END)
  e1:SetValue(scl)
  Duel.RegisterEffect(e1,tp)
 end
end
