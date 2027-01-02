--Combustion Oni Bunsel
local s,id=GetID()
local R=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 Duel.AddCustomActivityCounter(id,ACTIVITY_CHAIN,s.chainfilter)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_SUMMON_SUCCESS)
 e:SetCategory(CATEGORY_DECKDES|CATEGORY_DESTROY)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_series={0x1a05}
function s.fire(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(R) end
function s.chainfilter(re) return not re:IsMonsterEffect() or s.fire(re:GetHandler()) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_CHAIN)==0 end
 local ef=Effect.CreateEffect(e:GetHandler())
 ef:SetType(EFFECT_TYPE_FIELD)
 ef:SetCode(EFFECT_CANNOT_ACTIVATE)
 ef:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH)
 ef:SetTargetRange(1,0)
 ef:SetValue(function(e,re,tp) return not s.chainfilter(re) end)
 ef:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(ef,tp)
end
function s.types(tp)
 local n=0
 for _,r in ipairs({RACE_PYRO,RACE_AQUA,RACE_THUNDER}) do
  if Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(r) end,tp,LOCATION_MZONE,0,1,nil) then n=n+1 end
 end
 return n
end
function s.max(tp)
 local n=s.types(tp)
 while n>0 and (not Duel.IsPlayerCanDiscardDeck(tp,n) or not Duel.IsPlayerCanDiscardDeck(1-tp,n)) do n=n-1 end
 return n
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.max(tp)>0 end
 Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,PLAYER_ALL,1)
end
function s.op(e,tp)
 local n=s.max(tp)
 if n==0 then return end
 local a={}
 for i=1,n do a[i]=i end
 local ct=Duel.AnnounceNumber(tp,table.unpack(a))
 Duel.DiscardDeck(tp,ct,REASON_EFFECT)
 local hit=Duel.GetOperatedGroup():IsExists(function(c) return c:IsLocation(LOCATION_GRAVE) and s.fire(c) end,1,nil)
 Duel.DiscardDeck(1-tp,ct,REASON_EFFECT)
 if hit and Duel.IsExistingMatchingCard(Card.IsMonster,tp,0,LOCATION_MZONE,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  Duel.Destroy(Duel.SelectMatchingCard(tp,Card.IsMonster,tp,0,LOCATION_MZONE,1,1,nil),REASON_EFFECT)
 end
end
