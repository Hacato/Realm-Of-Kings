--Chemicalize Salamander
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()
local R=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetRange(LOCATION_HAND)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(s.spcon)
 e:SetTarget(s.sptg)
 e:SetOperation(s.spop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_ATKCHANGE)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,1})
 e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END)
 e2:SetCondition(function() return Duel.IsMainPhase() end)
 e2:SetCost(s.cost)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_series={0x1a05}
function s.filter(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(R) and c:IsAbleToGraveAsCost() end
function s.check(g,e,tp,mg) return g:CheckDifferentPropertyBinary(function(c) return c:GetRace()&R end) and Duel.GetMZoneCount(tp,g)>0 end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler();local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_HAND|LOCATION_MZONE,0,c)
 return aux.SelectUnselectGroup(g,e,tp,2,2,s.check,0)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_HAND|LOCATION_MZONE,0,e:GetHandler())
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.check,1,tp,HINTMSG_TOGRAVE,nil,nil,true)
 if #sg==0 then return false end
 sg:KeepAlive();e:SetLabelObject(sg);return true
end
function s.spop(e,tp)
 local g=e:GetLabelObject();if g then Duel.SendtoGrave(g,REASON_COST);g:DeleteGroup() end
end
function s.deckfilter(c) return c:IsMonster() and c:IsRace(RACE_PYRO) and c:IsAbleToDeckAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.deckfilter,tp,LOCATION_GRAVE,0,3,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.deckfilter,tp,LOCATION_GRAVE,0,3,3,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) and Duel.IsExistingMatchingCard(Card.IsMonster,tp,0,LOCATION_GRAVE,1,nil) end
end
function s.op(e,tp)
 local n=Duel.GetMatchingGroupCount(Card.IsMonster,tp,0,LOCATION_GRAVE,nil)*500
 if n==0 then return end
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 for tc in g:Iter() do
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetValue(-n)
  e1:SetReset(RESETS_STANDARD_PHASE_END)
  tc:RegisterEffect(e1)
 end
end
