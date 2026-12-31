--HN First Fantasy Dive
local s,id=GetID()
function s.initial_effect(c)
 Duel.AddCustomActivityCounter(id,ACTIVITY_NORMALSUMMON,function(c) return c:IsOriginalSetCard(0x4998) and c:IsFaceup() end)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_TODECK+CATEGORY_SUMMON)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.cpu(c) return c:IsMonster() and c:IsOriginalSetCard(0x1998) and c:IsAbleToDeck() end
function s.beta(c) return c:IsOriginalSetCard(0x4998) and c:IsSummonable(true,nil) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cpu,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(s.beta,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil) end
end
function s.op(e,tp)
 local g=Duel.GetMatchingGroup(s.cpu,tp,LOCATION_HAND+LOCATION_MZONE,0,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local sg=g:Select(tp,1,#g,nil)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 local ct=sg:FilterCount(function(c) return c:IsLocation(LOCATION_DECK+LOCATION_EXTRA) end,nil)
 if ct==0 then return end
 local bc=Duel.GetMatchingGroup(s.beta,tp,LOCATION_HAND+LOCATION_DECK,0,nil)
 if #bc>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
  local tc=bc:Select(tp,1,1,nil):GetFirst()
  Duel.Summon(tp,tc,true,nil)
 end
 if ct<=1 then return end
 local c=e:GetHandler()
 local f=Effect.CreateEffect(c)
 f:SetType(EFFECT_TYPE_FIELD)
 f:SetCode(EFFECT_SET_SUMMON_COUNT_LIMIT)
 f:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 f:SetTargetRange(1,0)
 f:SetValue(ct)
 f:SetReset(RESET_PHASE+PHASE_END)
 Duel.RegisterEffect(f,tp)
 local r=Effect.CreateEffect(c)
 r:SetType(EFFECT_TYPE_FIELD)
 r:SetCode(EFFECT_CANNOT_SUMMON)
 r:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 r:SetTargetRange(1,0)
 r:SetTarget(function(e,c) return not c:IsOriginalSetCard(0x4998) and Duel.GetCustomActivityCount(id,tp,ACTIVITY_NORMALSUMMON)>0 end)
 r:SetReset(RESET_PHASE+PHASE_END)
 Duel.RegisterEffect(r,tp)
 local z=r:Clone()
 z:SetCode(EFFECT_CANNOT_MSET)
 z:SetTarget(function(e,c) return Duel.GetCustomActivityCount(id,tp,ACTIVITY_NORMALSUMMON)>0 end)
 Duel.RegisterEffect(z,tp)
end
