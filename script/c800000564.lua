--Roaring Firestorm Volcalize Phoenix
local s,id=GetID()
local R=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 c:EnableReviveLimit()
 local ep=Effect.CreateEffect(c)
 ep:SetType(EFFECT_TYPE_SINGLE)
 ep:SetCode(EFFECT_SPSUMMON_CONDITION)
 ep:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 ep:SetValue(aux.FALSE)
 c:RegisterEffect(ep)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(LOCATION_HAND)
 e:SetCondition(s.spcon)
 e:SetTarget(s.sptg)
 e:SetOperation(s.spop)
 c:RegisterEffect(e)
 local ei=Effect.CreateEffect(c)
 ei:SetType(EFFECT_TYPE_SINGLE)
 ei:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 ei:SetValue(1)
 c:RegisterEffect(ei)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCategory(CATEGORY_DAMAGE)
 e1:SetCountLimit(1,id)
 e1:SetCost(s.damcost)
 e1:SetTarget(s.damtg)
 e1:SetOperation(s.damop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCategory(CATEGORY_DESTROY)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(s.cost_a)
 e2:SetTarget(s.tg_a)
 e2:SetOperation(s.op_a)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetCost(s.cost_t)
 e3:SetTarget(s.tg_t)
 e3:SetOperation(s.op_t)
 c:RegisterEffect(e3)
end
function s.fire(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(R) end
function s.spfilter(c,tp) return s.fire(c) and (c:IsLocation(LOCATION_GRAVE) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 or c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and Duel.GetMZoneCount(tp,c)>0) and c:IsAbleToRemoveAsCost() end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,1,nil,tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,1,1,nil,tp)
 if #g==0 then return false end
 g:KeepAlive();e:SetLabelObject(g);return true
end
function s.spop(e,tp)
 local g=e:GetLabelObject();Duel.Remove(g,POS_FACEUP,REASON_COST);g:DeleteGroup()
end
function s.types(tp)
 local n=0
 for _,r in ipairs({RACE_PYRO,RACE_AQUA,RACE_THUNDER}) do
  if Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(r) end,tp,LOCATION_MZONE,0,1,nil) then n=n+1 end
 end
 return n
end
function s.damfilter(c) return c:IsMonster() and (c:IsAttribute(ATTRIBUTE_FIRE) or c:IsRace(RACE_PYRO)) and c:IsAbleToGraveAsCost() end
function s.damcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.damfilter,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.damfilter,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.types(tp)>0 end
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000*s.types(tp))
end
function s.damop(e,tp) Duel.Damage(1-tp,1000*s.types(tp),REASON_EFFECT) end
function s.rec(c,r) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(r) and c:IsAbleToDeckAsCost() and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) end
function s.cost(e,tp,chk,r)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,r) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.rec,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,r),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.cost_a(e,tp,eg,ep,ev,re,r,rp,chk) return s.cost(e,tp,chk,RACE_AQUA) end
function s.cost_t(e,tp,eg,ep,ev,re,r,rp,chk) return s.cost(e,tp,chk,RACE_THUNDER) end
function s.spell(c) return c:IsSpellTrap() end
function s.mon(c) return c:IsFaceup() and c:HasLevel() and c:IsLevelBelow(9) end
function s.tg(e,tp,chk,f,loc)
 if chk==0 then return Duel.IsExistingMatchingCard(f,tp,0,loc,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,loc)
end
function s.tg_a(e,tp,eg,ep,ev,re,r,rp,chk) return s.tg(e,tp,chk,s.spell,LOCATION_SZONE|LOCATION_FZONE) end
function s.tg_t(e,tp,eg,ep,ev,re,r,rp,chk) return s.tg(e,tp,chk,s.mon,LOCATION_MZONE) end
function s.op(e,tp,f,loc)
 local g=Duel.GetMatchingGroup(f,tp,0,loc,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local sg=g:Select(tp,1,math.min(2,#g),nil)
 Duel.Destroy(sg,REASON_EFFECT)
end
function s.op_a(e,tp) s.op(e,tp,s.spell,LOCATION_SZONE|LOCATION_FZONE) end
function s.op_t(e,tp) s.op(e,tp,s.mon,LOCATION_MZONE) end
