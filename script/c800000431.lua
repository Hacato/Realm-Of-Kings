--Fancy HERO Ayame
local s,id=GetID()
local AYAME_SUMMON=SUMMON_TYPE_SPECIAL+0x31
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
 e:SetCode(EVENT_SUMMON_SUCCESS)
 e:SetOperation(s.nsop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetCode(EFFECT_SPSUMMON_PROC)
 e2:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e2:SetRange(LOCATION_HAND)
 e2:SetValue(AYAME_SUMMON)
 e2:SetCondition(s.spcon)
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
 e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e3:SetCode(EVENT_SPSUMMON_SUCCESS)
 e3:SetCondition(function(e) return e:GetHandler():IsSummonType(AYAME_SUMMON) end)
 e3:SetTarget(s.tg)
 e3:SetOperation(s.op)
 c:RegisterEffect(e3)
end
s.listed_series={0x9008}
function s.nsop(e,tp)
 local c=e:GetHandler()
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_SET_BASE_ATTACK)
 e1:SetValue(2000)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e1)
end
function s.filter(c) return c:IsFaceup() and c:IsSetCard(0x9008) end
function s.spcon(e,c)
 if c==nil then return true end
 return Duel.CheckReleaseGroup(c:GetControler(),s.filter,3,false,3,true,c,c:GetControler(),nil,false,nil)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.SelectReleaseGroup(tp,s.filter,3,3,false,true,true,c,nil,nil,false,nil)
 if #g>0 then g:KeepAlive();e:SetLabelObject(g);return true end
 return false
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=e:GetLabelObject()
 if g then Duel.Release(g,REASON_COST);g:DeleteGroup() end
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,#g*800)
end
function s.op(e,tp)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
 local n=Duel.Destroy(g,REASON_EFFECT)
 if n>0 then Duel.BreakEffect();Duel.Damage(1-tp,n*800,REASON_EFFECT) end
end
