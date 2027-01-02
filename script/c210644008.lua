Duel.LoadScript("fiend-mask-utility.lua")
local s,id=GetID()
s.listed_names={48948935,49064413}
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,aux.FilterBoolFunctionEx(Card.IsAttribute,ATTRIBUTE_DARK),s.matfilter)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F) e:SetCode(EVENT_PAY_LPCOST)
 e:SetRange(LOCATION_MZONE) e:SetOperation(s.atkop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_QUICK_O) e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_MZONE) e2:SetCountLimit(1)
 e2:SetTarget(s.tg) e2:SetOperation(s.op)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O) e3:SetCode(EVENT_LEAVE_FIELD)
 e3:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
 e3:SetCondition(s.spcon) e3:SetTarget(s.sptg) e3:SetOperation(s.spop)
 c:RegisterEffect(e3)
end
function s.matfilter(c,fc,sumtype,tp) return c:IsRace(RACE_FIEND,fc,sumtype,tp) and c:IsLevel(8) end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 local x=Effect.CreateEffect(c)
 x:SetType(EFFECT_TYPE_SINGLE) x:SetCode(EFFECT_UPDATE_ATTACK) x:SetValue(ev)
 x:SetReset(RESET_EVENT|RESETS_STANDARD) c:RegisterEffect(x)
end
function s.bounce(c) return c:IsFaceup() and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.bounce,tp,LOCATION_ONFIELD,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_ONFIELD)
end
function s.equipfilter(c,e) return c:IsFaceup() and c:IsCanBeEffectTarget(e) and not c:IsImmuneToEffect(e) end
function s.spellfilter(c,e) return c:IsFaceup() and c:IsSpell() and c:IsCanBeEffectTarget(e) end
function s.maskfilter(c,e,tp)
 if not FiendMask.IsMask(c) or not c:IsType(TYPE_SPELL|TYPE_TRAP) or c:IsForbidden() then return false end
 if not c:CheckUniqueOnField(tp) then return false end
 local te=c:GetActivateEffect()
 if not te then return false end
 for _,x in ipairs({Duel.GetPlayerEffect(tp,EFFECT_CANNOT_ACTIVATE)}) do
  local val=x:GetValue()
  if type(val)~="function" or val(x,te,tp) then return false end
 end
 local code=c:GetOriginalCode()
 if code==82432018 or code==56948373 or code==210644013 then
  return Duel.IsExistingMatchingCard(s.equipfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,te)
 elseif code==20765952 then
  return Duel.IsExistingMatchingCard(s.spellfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,c,te)
 elseif code==57882509 then
  local a=Duel.GetAttacker()
  return a and a:IsOnField() and a:IsCanBeEffectTarget(te)
 elseif code==22610082 then return c:IsAbleToDeck()
 elseif code==29549364 or code==210644015 or code==210644016 then return true
 elseif code==210644011 or code==210644012 then
  return FiendMask.CanResolveCustom and FiendMask.CanResolveCustom(c,e,tp)
 end
 return false
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetMatchingGroup(s.bounce,tp,LOCATION_ONFIELD,0,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local b=g:Select(tp,1,1,nil)
 if Duel.SendtoHand(b,nil,REASON_EFFECT)==0 or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 local masks=Duel.GetMatchingGroup(s.maskfilter,tp,LOCATION_HAND,0,nil,e,tp)
 if #masks==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,3)) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
 local c=masks:Select(tp,1,1,nil):GetFirst()
 local code=c:GetOriginalCode()
 local te=c:GetActivateEffect()
 if not Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then return end
 Duel.Hint(HINT_CARD,0,c:GetCode())
 if not c:IsDisabled() then
  if code==82432018 or code==56948373 or code==210644013 then
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
   local tc=Duel.SelectMatchingCard(tp,s.equipfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,te):GetFirst()
   if tc and Duel.Equip(tp,c,tc) then
    local x=Effect.CreateEffect(c)
    x:SetType(EFFECT_TYPE_SINGLE) x:SetCode(EFFECT_EQUIP_LIMIT)
    x:SetProperty(EFFECT_FLAG_CANNOT_DISABLE) x:SetValue(function(e,cc) return cc==e:GetLabelObject() end)
    x:SetLabelObject(tc) x:SetReset(RESET_EVENT|RESETS_STANDARD) c:RegisterEffect(x)
   end
  elseif code==20765952 then
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
   local tc=Duel.SelectMatchingCard(tp,s.spellfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,c,te):GetFirst()
   if tc then c:SetCardTarget(tc) end
  elseif code==57882509 then
   local a=Duel.GetAttacker()
   if a and a:IsFaceup() and a:IsOnField() and not a:IsImmuneToEffect(te) then
    local x=Effect.CreateEffect(c)
    x:SetType(EFFECT_TYPE_SINGLE) x:SetCode(EFFECT_UPDATE_ATTACK) x:SetValue(-700)
    x:SetReset(RESETS_STANDARD_PHASE_END) a:RegisterEffect(x)
   end
  elseif code==22610082 then Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
  elseif code==210644011 or code==210644012 then FiendMask.ResolveCustom(c,e,tp) end
 end
 -- Normal S/T are placed for this resolution only; no fabricated activation or fake chain.
 if c:IsLocation(LOCATION_SZONE) and not c:IsType(TYPE_CONTINUOUS|TYPE_EQUIP|TYPE_FIELD) then
  Duel.SendtoGrave(c,REASON_RULE)
 end
 if c:IsLocation(LOCATION_SZONE) and c:IsType(TYPE_EQUIP) and not c:GetEquipTarget() then Duel.SendtoGrave(c,REASON_RULE) end
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(c:GetOwner())
  and c:GetReasonPlayer()==1-c:GetOwner() and c:IsReason(REASON_EFFECT)
end
function s.spfilter(c,e,tp)
 return c:IsCode(48948935,49064413) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.max(tp)
 local n=math.min(2,Duel.GetLocationCount(tp,LOCATION_MZONE))
 if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then n=math.min(n,1) end
 return n
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.max(tp)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local n=s.max(tp)
 if n<=0 then return end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,nil,e,tp)
 local sg=aux.SelectUnselectGroup(g,e,tp,1,n,aux.dncheck,1,tp,HINTMSG_SPSUMMON)
 if sg and #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,true,false,POS_FACEUP) end
end
