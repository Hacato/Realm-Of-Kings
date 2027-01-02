--Puella Magi Kyoko Sakura
Duel.LoadScript("puella-second.lua")
local s,id=GetID()
local P=PuellaSecond
local TOKEN=210633300
s.counter_place_list={COUNTER_SPELL}
s.listed_names={id,TOKEN}
s.listed_series={0xf72}
function s.initial_effect(c)
 P.Base(c,id,2,1,300)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_PZONE)
 e:SetCost(P.OneCounter) e:SetOperation(s.lockop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_IGNITION) e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1) e2:SetCategory(CATEGORY_TOKEN|CATEGORY_SPECIAL_SUMMON)
 e2:SetCost(s.tokencost) e2:SetTarget(s.tokentg) e2:SetOperation(s.tokenop)
 c:RegisterEffect(e2)
end
function s.pmfilter(c) return c:IsFaceup() and c:IsSetCard(P.PM) end
function s.limit(tp)
 Duel.SetChainLimitTillChainEnd(function(e,rp,p) return p==tp end)
end
function s.lockop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 local x=Effect.CreateEffect(c)
 x:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) x:SetCode(EVENT_SUMMON_SUCCESS)
 x:SetOperation(function(x,tp,eg) if eg and eg:IsExists(s.pmfilter,1,nil) then s.limit(tp) end end)
 x:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(x,tp)
 local y=x:Clone() y:SetCode(EVENT_SPSUMMON_SUCCESS) Duel.RegisterEffect(y,tp)
 local z=Effect.CreateEffect(c)
 z:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) z:SetCode(EVENT_CHAIN_END)
 z:SetOperation(function(z,tp)
  local yes,g=Duel.CheckEvent(EVENT_SPSUMMON_SUCCESS,true)
  if yes and g and g:IsExists(s.pmfilter,1,nil) then s.limit(tp) end
 end)
 z:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(z,tp)
end
function s.tokenlegal(tp)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN,P.PM,TYPE_MONSTER|TYPE_NORMAL|TYPE_TOKEN,2100,2000,7,RACE_SPELLCASTER,ATTRIBUTE_FIRE)
end
function s.tokenmax(tp)
 if not s.tokenlegal(tp) then return 0 end
 local n=math.min(2,Duel.GetLocationCount(tp,LOCATION_MZONE))
 if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then n=math.min(n,1) end
 return n
end
function s.tokencost(e,tp,eg,ep,ev,re,r,rp,chk)
 local opts=P.CountCost(e,tp,s.tokenmax(tp))
 if chk==0 then return #opts>0 end
 P.Pay(e,tp,opts)
end
function s.tokentg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.tokenmax(tp)>0 end
 local n=e:GetLabel()
 Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,n,tp,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,n,tp,0)
end
function s.tokenop(e,tp)
 local n=math.min(e:GetLabel(),s.tokenmax(tp))
 for i=1,n do
  local token=Duel.CreateToken(tp,TOKEN)
  if Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP) then
   local x=Effect.CreateEffect(e:GetHandler())
   x:SetType(EFFECT_TYPE_SINGLE) x:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
   x:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
   x:SetReset(RESET_EVENT|RESETS_STANDARD)
   token:RegisterEffect(x,true)
   local y=x:Clone()
   y:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
   y:SetValue(function(e,c) return c and not (c:IsType(TYPE_LINK) and c:IsSetCard(P.PM)) end)
   token:RegisterEffect(y,true)
  end
 end
 Duel.SpecialSummonComplete()
end
