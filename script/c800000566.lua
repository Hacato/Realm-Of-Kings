--Vande the Electric Lion
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCategory(CATEGORY_DECKDES)
 e:SetCountLimit(1,id)
 e:SetCondition(function(e,tp) return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)<=2 end)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.num(tp)
 local n=0
 for _,r in ipairs({RACE_PYRO,RACE_AQUA,RACE_THUNDER}) do
  if Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(r) end,tp,LOCATION_MZONE,0,1,nil) then n=n+1 end
 end
 return n*2
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local n=s.num(tp)
 if chk==0 then return n>0 and Duel.IsPlayerCanDiscardDeck(tp,n) and Duel.IsPlayerCanDiscardDeck(1-tp,n) end
 Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,PLAYER_ALL,n)
end
function s.op(e,tp)
 local n=s.num(tp)
 if n==0 then return end
 Duel.DiscardDeck(tp,n,REASON_EFFECT)
 Duel.DiscardDeck(1-tp,n,REASON_EFFECT)
end
