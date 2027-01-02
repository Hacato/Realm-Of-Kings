--Blackwing - Roost
--Restored from the original source; official Black-Winged Dragon remains untouched.
local s,id=GetID()
local DRAGON=9012916
local BLACKWING=0x33
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 c:RegisterEffect(e1)
 --Grant the Quick form of the stock ignition, sharing its existing once-per-turn.
 local q=Effect.CreateEffect(c)
 q:SetDescription(aux.Stringid(DRAGON,0))
 q:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_DAMAGE)
 q:SetType(EFFECT_TYPE_QUICK_O)
 q:SetCode(EVENT_FREE_CHAIN)
 q:SetProperty(EFFECT_FLAG_CARD_TARGET)
 q:SetRange(LOCATION_MZONE)
 q:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E|TIMING_MAIN_END|TIMING_END_PHASE)
 q:SetCondition(s.qcon)
 q:SetCost(s.qcost)
 q:SetTarget(s.qtgt)
 q:SetOperation(s.qop)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_GRANT)
 e2:SetRange(LOCATION_FZONE)
 e2:SetTargetRange(LOCATION_MZONE,0)
 e2:SetTarget(function(e,tc) return tc:IsFaceup() and tc:IsCode(DRAGON) end)
 e2:SetLabelObject(q)
 c:RegisterEffect(e2)
 --Normal Summon one Blackwing and take its original ATK only after success
 local e3=Effect.CreateEffect(c)
 e3:SetCategory(CATEGORY_SUMMON|CATEGORY_DAMAGE)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_FZONE)
 e3:SetCountLimit(1)
 e3:SetCondition(s.nscon)
 e3:SetTarget(s.nstg)
 e3:SetOperation(s.nsop)
 c:RegisterEffect(e3)
 --Exactly three total uses across both Summon event types per face-up copy.
 local e4=Effect.CreateEffect(c)
 e4:SetCategory(CATEGORY_DAMAGE)
 e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetCode(EVENT_SUMMON_SUCCESS)
 e4:SetRange(LOCATION_FZONE)
 e4:SetCost(s.dmcost)
 e4:SetTarget(s.dmtg)
 e4:SetOperation(s.dmop)
 c:RegisterEffect(e4)
 local e5=e4:Clone()
 e5:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e5)
end
s.listed_names={DRAGON}
s.listed_series={BLACKWING}
function s.getign(c)
 for _,eff in ipairs({c:GetOwnEffects()}) do
  if eff:IsHasType(EFFECT_TYPE_IGNITION) and eff:GetDescription()==aux.Stringid(DRAGON,0)
   and (eff:GetCategory()&(CATEGORY_ATKCHANGE|CATEGORY_DAMAGE))==(CATEGORY_ATKCHANGE|CATEGORY_DAMAGE)
   and eff:GetCost() and eff:GetTarget() and eff:GetOperation() then return eff end
 end
end
function s.qcon(e,tp,eg,ep,ev,re,r,rp)
 local ign=s.getign(e:GetHandler())
 return ign and ign:CheckCountLimit(tp)
end
function s.qcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local ign=s.getign(e:GetHandler())
 if chk==0 then return ign and ign:CheckCountLimit(tp) and ign:GetCost()(e,tp,eg,ep,ev,re,r,rp,0) end
 if not ign then return end
 e:SetLabelObject(ign)
 ign:UseCountLimit(tp)
 ign:GetCost()(e,tp,eg,ep,ev,re,r,rp,1)
end
function s.qtgt(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local ign=s.getign(e:GetHandler())
 if not ign then return false end
 return ign:GetTarget()(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
end
function s.qop(e,tp,eg,ep,ev,re,r,rp)
 local ign=e:GetLabelObject()
 if ign then ign:GetOperation()(e,tp,eg,ep,ev,re,r,rp) end
end
function s.confilter(c)
 return c:IsFaceup() and (c:IsCode(DRAGON) or (c:IsSetCard(BLACKWING) and c:IsType(TYPE_SYNCHRO)))
end
function s.nscon(e,tp)
 return Duel.IsExistingMatchingCard(s.confilter,tp,LOCATION_MZONE,0,1,nil)
end
function s.nsfilter(c)
 return c:IsSetCard(BLACKWING) and c:IsSummonable(true,nil)
end
function s.nstg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.nsfilter,tp,LOCATION_HAND,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,tp,LOCATION_HAND)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,0)
end
function s.nsop(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.nsfilter,tp,LOCATION_HAND,0,1,1,nil):GetFirst()
 if not tc then return end
 --Duel.Summon may reserve its summon until the current chain finishes. Listen
 --for that exact card's successful Normal Summon instead of assuming success.
 local e2
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
 e1:SetCode(EVENT_SUMMON_SUCCESS)
 e1:SetLabelObject(tc)
 e1:SetCondition(function(e,tp,eg) return eg:IsContains(e:GetLabelObject()) and e:GetLabelObject():IsSummonPlayer(tp) end)
 e1:SetOperation(function(e,tp)
  local tc=e:GetLabelObject()
  local atk=math.max(0,tc:GetTextAttack())
  if e2 then e2:Reset() end
  e:Reset()
  if atk>0 then Duel.Damage(tp,atk,REASON_EFFECT) end
 end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
 e2=Effect.CreateEffect(e:GetHandler())
 e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_SUMMON_NEGATED)
 e2:SetLabelObject(tc)
 e2:SetCondition(function(e,tp,eg) return eg:IsContains(e:GetLabelObject()) end)
 e2:SetOperation(function(e,tp) e1:Reset();e:Reset() end)
 e2:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e2,tp)
 Duel.Summon(tp,tc,true,nil)
end
function s.dmcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:GetFlagEffect(id)<3 end
 c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
end
function s.dmtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,PLAYER_ALL,700)
end
function s.dmop(e,tp)
 Duel.Damage(tp,700,REASON_EFFECT,true)
 Duel.Damage(1-tp,700,REASON_EFFECT,true)
 Duel.RDComplete()
end
