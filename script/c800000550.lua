--Demolition Perforation
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DESTROY|CATEGORY_DRAW|CATEGORY_DAMAGE)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_SUMMON_SUCCESS)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(s.con)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=e:Clone()
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e2)
end
s.listed_series={0x801}
function s.con(e,tp,eg)
 return eg:IsExists(function(c) return c:IsControler(1-tp) and c:IsFaceup() and c:HasLevel() and c:IsLevelAbove(7) end,1,nil) and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsRace,RACE_WYRM),tp,LOCATION_MZONE,0,1,nil)
end
function s.stfilter(c)
 return c:IsSpellTrap() and c:IsDestructable()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.stfilter,tp,LOCATION_ONFIELD,0,1,e:GetHandler()) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_ONFIELD)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DRAW,nil,0,PLAYER_ALL,1)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000)
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(1-tp,s.stfilter,1-tp,0,LOCATION_ONFIELD,1,1,e:GetHandler())
 local tc=g:GetFirst()
 if not tc then return end
 local typ=tc:IsType(TYPE_SPELL) and TYPE_SPELL or tc:IsType(TYPE_TRAP) and TYPE_TRAP or 0
 if Duel.Destroy(tc,REASON_EFFECT)==0 then return end
 if typ==TYPE_SPELL then
  Duel.BreakEffect()
  Duel.Draw(tp,1,REASON_EFFECT)
  Duel.Draw(1-tp,1,REASON_EFFECT)
 elseif typ==TYPE_TRAP then Duel.Damage(1-tp,1000,REASON_EFFECT) end
end
