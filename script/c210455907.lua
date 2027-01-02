--Elemental HERO Twinkle Neos
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcCode2(c,CARD_NEOS,13857930,false,false)
 Fusion.AddContactProc(c,s.contactfil,s.contactop,s.splimit)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DESTROY|CATEGORY_POSITION)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCondition(function(e,tp) return Duel.IsPhase(PHASE_MAIN1) end)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_names={CARD_NEOS,13857930}
s.material_setcode={SET_HERO,SET_ELEMENTAL_HERO,SET_NEOS,SET_NEO_SPACIAN}
function s.contactfil(tp)
 return Duel.GetMatchingGroup(Card.IsAbleToDeckOrExtraAsCost,tp,LOCATION_ONFIELD,0,nil)
end
function s.contactop(g,tp)
 Duel.ConfirmCards(1-tp,g)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL)
end
function s.splimit(e,se,sp,st)
 return not e:GetHandler():IsLocation(LOCATION_EXTRA)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,PLAYER_ALL,LOCATION_ONFIELD)
end
function s.setfilter(c)
 return c:IsFaceup() and c:IsCanTurnSet()
end
function s.doublebp(e,tp)
 -- It is the next Battle Phase actually begun, not the next turn's skipped phase.
 -- Do not accumulate multiple grants of the same once-double-BP rule.
 if Duel.IsPlayerAffectedByEffect(tp,EFFECT_BP_TWICE) then return end
 local c=e:GetHandler()
 local started=false
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_BP_TWICE)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e1:SetTargetRange(1,0)
 e1:SetValue(1) -- optional second Battle Phase (official Claudius / Weather Report convention)
 Duel.RegisterEffect(e1,tp)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_PHASE_START+PHASE_BATTLE_START)
 e2:SetCondition(function() return Duel.IsTurnPlayer(tp) end)
 e2:SetOperation(function() started=true end)
 Duel.RegisterEffect(e2,tp)
 local e3=Effect.CreateEffect(c)
 local e4=Effect.CreateEffect(c)
 local function cleanup()
  e1:Reset();e2:Reset();e3:Reset();e4:Reset()
 end
 for i,te in ipairs({e3,e4}) do
  te:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  te:SetCode(EVENT_PHASE|(i==1 and PHASE_BATTLE or PHASE_END))
  te:SetCondition(function() return started and Duel.IsTurnPlayer(tp) end)
  te:SetOperation(cleanup)
  Duel.RegisterEffect(te,tp)
 end
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
 local tc=g:GetFirst()
 if not tc then return end
 local typ=tc:GetType()
 if Duel.Destroy(tc,REASON_EFFECT)==0 or not Duel.GetOperatedGroup():IsContains(tc) then return end
 if (typ&TYPE_MONSTER)~=0 and (typ&(TYPE_SPELL|TYPE_TRAP))==0 then
  s.doublebp(e,tp)
 elseif (typ&TYPE_SPELL)~=0 then
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_FIELD)
  e1:SetCode(EFFECT_DIRECT_ATTACK)
  e1:SetTargetRange(LOCATION_MZONE,0)
  e1:SetReset(RESET_PHASE|PHASE_END)
  Duel.RegisterEffect(e1,tp)
 elseif (typ&TYPE_TRAP)~=0 then
  local sg=Duel.GetMatchingGroup(s.setfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
  if #sg==0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
  local tg=sg:Select(tp,0,#sg,nil)
  if #tg>0 then Duel.ChangePosition(tg,POS_FACEDOWN_DEFENSE) end
 end
end
