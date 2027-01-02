--Fire Fall Blaze Barrier
local s,id=GetID()
local R=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCategory(CATEGORY_DECKDES|CATEGORY_ATKCHANGE)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(s.con)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.high(c) return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsLevelAbove(7) end
function s.con(e,tp)
 local a=Duel.GetAttacker()
 return a and a:IsControler(1-tp) and a:HasLevel() and a:IsLevelBelow(8) and Duel.IsExistingMatchingCard(s.high,tp,LOCATION_MZONE,0,1,nil)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,3) end
 Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,3)
end
function s.sent(c) return c:IsLocation(LOCATION_GRAVE) and c:IsMonster() and c:IsRace(R) end
function s.op(e,tp)
 if Duel.DiscardDeck(tp,3,REASON_EFFECT)==0 then return end
 local n=Duel.GetOperatedGroup():FilterCount(s.sent,nil)
 if n==0 then return end
 for tc in aux.Next(Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)) do
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetValue(-400*n)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e1)
 end
end
