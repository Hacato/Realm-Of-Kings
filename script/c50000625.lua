--Transformed Telethia Kallian
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_SPSUMMON_PROC)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e1:SetRange(LOCATION_HAND)
 e1:SetCondition(s.spcon)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetValue(1)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_FIELD)
 e4:SetCode(EFFECT_CHANGE_DAMAGE)
 e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e4:SetRange(LOCATION_MZONE)
 e4:SetTargetRange(1,0)
 e4:SetValue(function(e,re,val,r,rp,rc) if (r&REASON_EFFECT)~=0 then return 0 else return val end end)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetDescription(aux.Stringid(id,0))
 e5:SetCategory(CATEGORY_DAMAGE+CATEGORY_RECOVER)
 e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e5:SetCode(EVENT_BATTLE_DESTROYING)
 e5:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e5:SetCondition(s.damcon)
 e5:SetTarget(s.damtg)
 e5:SetOperation(s.damop)
 c:RegisterEffect(e5)
end
function s.filter(c)
 return c:IsMonster() and c:IsAttribute(ATTRIBUTE_LIGHT|ATTRIBUTE_WIND) and c:IsAbleToRemoveAsCost()
end
function s.rescon(g)
 return g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_LIGHT) and g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_WIND)
end
function s.spcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_GRAVE,0,nil)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and aux.SelectUnselectGroup(g,e,tp,2,2,s.rescon,0)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_GRAVE,0,nil)
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.rescon,1,tp,HINTMSG_REMOVE,nil,nil,true)
 if sg and #sg==2 then sg:KeepAlive() e:SetLabelObject(sg) return true end
 return false
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
 local sg=e:GetLabelObject()
 if not sg then return end
 Duel.Remove(sg,POS_FACEUP,REASON_COST)
 sg:DeleteGroup()
end
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
 local bc=e:GetHandler():GetBattleTarget()
 return bc and bc:IsPreviousControler(1-tp) and bc:IsReason(REASON_BATTLE)
end
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local bc=e:GetHandler():GetBattleTarget()
 local atk=math.max(0,bc:GetBaseAttack(),bc:GetBaseDefense())
 Duel.SetTargetPlayer(1-tp)
 Duel.SetTargetParam(atk)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,atk)
 Duel.SetPossibleOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,math.floor(atk/2))
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
 local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
 local dam=Duel.Damage(p,d,REASON_EFFECT)
 if dam>0 then Duel.Recover(tp,math.floor(dam/2),REASON_EFFECT) end
end
