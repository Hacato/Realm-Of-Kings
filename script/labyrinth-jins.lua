-- Scoped implementation shared solely by the three archive Jin monsters.
LabyrinthJins=LabyrinthJins or {}
local L=LabyrinthJins
function L.Placeable(c,tp,code)
 return c:IsCode(code) and not c:IsForbidden() and c:CheckUniqueOnField(tp)
  and aux.nvfilter(c)
end
function L.SpecialPiece(c,e,tp,code)
 return c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and aux.nvfilter(c)
end
function L.Init(c,id,code,mode)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE) e:SetRange(LOCATION_HAND)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(function(e,sc)
  if not sc then return true end
  local p=sc:GetControler()
  return Duel.GetLocationCount(p,LOCATION_MZONE)>0 and Duel.GetLocationCount(p,LOCATION_SZONE)>0
   and Duel.IsExistingMatchingCard(L.Placeable,p,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,nil,p,code)
 end)
 -- Placement occurs during the actual procedure selection: returning false on
 -- failure aborts the engine summon, unlike a procedure operation return value.
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,sc)
  if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
  local tc=Duel.SelectMatchingCard(tp,L.Placeable,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,tp,code):GetFirst()
  if not tc or not Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then return false end
  local x=Effect.CreateEffect(c)
  x:SetType(EFFECT_TYPE_SINGLE) x:SetCode(EFFECT_CHANGE_TYPE)
  x:SetProperty(EFFECT_FLAG_CANNOT_DISABLE) x:SetValue(TYPE_SPELL|TYPE_CONTINUOUS)
  x:SetReset((RESET_EVENT|RESETS_STANDARD)&~RESET_TURN_SET)
  tc:RegisterEffect(x)
  return tc:IsLocation(LOCATION_SZONE) and tc:IsFaceup()
 end)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_DESTROY|(mode==1 and CATEGORY_REMOVE or mode==2 and CATEGORY_POSITION or 0))
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_NO_TURN_RESET)
 e2:SetRange(LOCATION_MZONE) e2:SetCountLimit(1)
 e2:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return false end
  if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,0,1,e:GetHandler())
   and Duel.IsExistingTarget(L.OppFilter,tp,0,LOCATION_MZONE,1,nil,mode,tp,e) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local a=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,0,1,1,e:GetHandler())
  e:SetLabelObject(a:GetFirst())
  Duel.Hint(HINT_SELECTMSG,tp,mode==1 and HINTMSG_REMOVE or mode==2 and HINTMSG_POSCHANGE or HINTMSG_DESTROY)
  local b=Duel.SelectTarget(tp,L.OppFilter,tp,0,LOCATION_MZONE,1,1,nil,mode,tp,e)
  if mode==3 then
   Duel.SetOperationInfo(0,CATEGORY_DESTROY,a+b,2,0,LOCATION_ONFIELD)
  else
   Duel.SetOperationInfo(0,CATEGORY_DESTROY,a,1,tp,LOCATION_ONFIELD)
   Duel.SetOperationInfo(0,mode==1 and CATEGORY_REMOVE or CATEGORY_POSITION,b,1,1-tp,LOCATION_MZONE)
  end
 end)
 e2:SetOperation(function(e,tp)
  local a=e:GetLabelObject();local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
  local b=g and a and (g-a):GetFirst()
  if not a or not a:IsRelateToEffect(e) or Duel.Destroy(a,REASON_EFFECT)==0
   or not Duel.GetOperatedGroup():IsContains(a) or not a:IsReason(REASON_DESTROY) then return end
  if not b or not b:IsRelateToEffect(e) then return end
  if mode==1 then L.TempBanish(e,tp,b,id)
  elseif mode==2 then
   if b:IsCanTurnSet() then Duel.ChangePosition(b,POS_FACEDOWN_DEFENSE) end
  else Duel.Destroy(b,REASON_EFFECT) end
 end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_QUICK_O) e3:SetCode(EVENT_FREE_CHAIN)
 e3:SetRange(LOCATION_MZONE) e3:SetHintTiming(0,TIMING_MAIN_END)
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetCondition(function(e,tp) return Duel.IsTurnPlayer(1-tp) and Duel.IsPhase(PHASE_MAIN1) end)
 e3:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk)
  local c=e:GetHandler()
  if chk==0 then return c:IsAbleToHandAsCost() end
  Duel.SendtoHand(c,nil,REASON_COST)
 end)
 e3:SetOperation(function(e,tp)
  local x=Effect.CreateEffect(e:GetHandler())
  x:SetType(EFFECT_TYPE_FIELD) x:SetCode(EFFECT_MUST_ATTACK)
  x:SetTargetRange(0,LOCATION_MZONE)
  x:SetReset(RESET_PHASE|PHASE_END)
  Duel.RegisterEffect(x,tp)
  local y=Effect.CreateEffect(e:GetHandler())
  y:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  y:SetCode(EVENT_PHASE_START|PHASE_BATTLE_START)
  y:SetOperation(function(y,tp)
   if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,L.SpecialPiece,tp,LOCATION_HAND|LOCATION_GRAVE,0,1,1,nil,y,tp,code)
    if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
   end
   y:Reset()
  end)
  Duel.RegisterEffect(y,tp)
 end)
 c:RegisterEffect(e3)
end
function L.OppFilter(c,mode,tp,e)
 if not c:IsFaceup() then return false end
 if mode==1 then return c:IsAbleToRemove(tp,POS_FACEUP,REASON_EFFECT|REASON_TEMPORARY,e) end
 if mode==2 then return not c:IsType(TYPE_LINK|TYPE_TOKEN) and c:IsCanTurnSet() end
 return true
end
function L.TempBanish(e,tp,tc,id)
 local pos=tc:GetPosition()
 if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT|REASON_TEMPORARY)==0 or not tc:IsLocation(LOCATION_REMOVED) then return end
 local fid=tc:GetFieldID()
 tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1,fid)
 local x=Effect.CreateEffect(e:GetHandler())
 x:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 x:SetCode(EVENT_PHASE|PHASE_END)
 x:SetLabelObject(tc)
 x:SetLabel(fid,pos)
 x:SetOperation(function(x,tp)
  local tc=x:GetLabelObject();local fid,pos=x:GetLabel()
  if tc:IsLocation(LOCATION_REMOVED) and tc:IsReason(REASON_TEMPORARY) and tc:GetFlagEffectLabel(id)==fid then
   Duel.ReturnToField(tc,pos)
  end
  x:Reset()
 end)
 x:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(x,tp)
end
