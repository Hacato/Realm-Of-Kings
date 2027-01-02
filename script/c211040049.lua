--Sobek, the Slime Serpent of the Nile
local s,id=GetID()
local TOKEN,DRAKE=21770261,5600127
-- Current printed Slime names; includes the canonical token and alt, and actual name-bearing monster cards.
local slimes={3918345,15771991,18914778,20056760,TOKEN,26905245,42166000,45206713,46821314,65877963,68638985,72291412,79387392,79387393,80250319,80551022,50000247,50000384,50000386,210030009,id}
function s.initial_effect(c)
 aux.AddNormalSummonProcedure(c,true,false,3,3)
 aux.AddNormalSetProcedure(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CANNOT_DISABLE_SUMMON)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_SUMMON_SUCCESS)
 e2:SetOperation(function() Duel.SetChainLimitTillChainEnd(aux.FALSE) end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e3:SetCode(EFFECT_UPDATE_ATTACK)
 e3:SetRange(LOCATION_MZONE)
 e3:SetValue(s.atkval)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,0))
 e4:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOKEN)
 e4:SetType(EFFECT_TYPE_IGNITION)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCountLimit(1,id)
 e4:SetTarget(s.tktg)
 e4:SetOperation(s.tkop)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetCategory(CATEGORY_DAMAGE)
 e5:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e5:SetProperty(EFFECT_FLAG_DELAY)
 e5:SetCode(EVENT_RELEASE)
 e5:SetRange(LOCATION_MZONE)
 e5:SetCountLimit(1,{id,1})
 e5:SetCondition(s.damcon)
 e5:SetTarget(s.damtg)
 e5:SetOperation(s.damop)
 c:RegisterEffect(e5)
 local e6=Effect.CreateEffect(c)
 e6:SetDescription(aux.Stringid(id,1))
 e6:SetCategory(CATEGORY_RELEASE|CATEGORY_SPECIAL_SUMMON)
 e6:SetType(EFFECT_TYPE_IGNITION)
 e6:SetRange(LOCATION_MZONE)
 e6:SetCountLimit(1,{id,2})
 e6:SetTarget(s.sptg)
 e6:SetOperation(s.spop)
 c:RegisterEffect(e6)
 local e7=Effect.CreateEffect(c)
 e7:SetDescription(aux.Stringid(id,2))
 e7:SetType(EFFECT_TYPE_IGNITION)
 e7:SetRange(LOCATION_MZONE)
 e7:SetCountLimit(1,{id,3})
 e7:SetOperation(s.nameop)
 c:RegisterEffect(e7)
end
s.listed_names={TOKEN,DRAKE,CARD_SLIFER,CARD_OBELISK,CARD_RA}
function s.slimefilter(c) return c:IsMonster() and c:IsCode(table.unpack(slimes)) end
function s.countfilter(c) return s.slimefilter(c) and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup()) end
function s.atkval(e,c)
 return Duel.GetMatchingGroupCount(s.countfilter,c:GetControler(),LOCATION_MZONE|LOCATION_GRAVE,LOCATION_MZONE|LOCATION_GRAVE,nil)*1000
end
function s.tokenlegal(tp)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN,0,TYPE_TOKEN|TYPE_MONSTER|TYPE_NORMAL,500,500,1,RACE_AQUA,ATTRIBUTE_WATER)
end
function s.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.tokenlegal(tp) end
 Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,tp,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function s.tkop(e,tp)
 if s.tokenlegal(tp) then Duel.SpecialSummon(Duel.CreateToken(tp,TOKEN),0,tp,tp,false,false,POS_FACEUP) end
end
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
 if not re or rp~=tp or not re:IsActiveType(TYPE_MONSTER) or re:GetActivateLocation()~=LOCATION_MZONE then return false end
 local rc=re:GetHandler()
 return rc and rc:IsAttribute(ATTRIBUTE_DIVINE) and eg:IsExists(Card.IsReason,1,nil,REASON_EFFECT)
end
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetTargetPlayer(1-tp)
 Duel.SetTargetParam(2000)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,2000)
end
function s.damop(e,tp)
 Duel.Damage(1-tp,2000,REASON_EFFECT)
end
function s.releasefilter(c,e,tp) return c:IsReleasableByEffect(e,tp) and not c:IsImmuneToEffect(e) end
function s.spfilter(c,e,tp,sg)
 if not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return false end
 return (c:IsLocation(LOCATION_DECK) and s.slimefilter(c)) or (c:IsLocation(LOCATION_EXTRA) and c:IsCode(DRAKE) and Duel.GetLocationCountFromEx(tp,tp,sg,c)>0)
end
function s.spcheck(sg,e,tp)
 return Duel.GetMZoneCount(tp,sg,tp,LOCATION_REASON_TOFIELD)>=#sg and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK|LOCATION_EXTRA,0,#sg,nil,e,tp,sg)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.releasefilter,tp,LOCATION_MZONE,0,nil,e,tp)
 local max=Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) and 1 or 2
 if chk==0 then return aux.SelectUnselectGroup(g,e,tp,1,max,s.spcheck,0) end
 Duel.SetOperationInfo(0,CATEGORY_RELEASE,g,1,tp,LOCATION_MZONE)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK|LOCATION_EXTRA)
end
function s.spop(e,tp)
 local g=Duel.GetMatchingGroup(s.releasefilter,tp,LOCATION_MZONE,0,nil,e,tp)
 local max=Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) and 1 or 2
 local rg=aux.SelectUnselectGroup(g,e,tp,1,max,s.spcheck,1,tp,HINTMSG_RELEASE)
 if #rg==0 then return end
 local n=Duel.Release(rg,REASON_EFFECT)
 if n==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<n then return end
 local sg=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK|LOCATION_EXTRA,0,nil,e,tp,nil)
 if #sg<n then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local selected=sg:Select(tp,n,n,nil)
 Duel.SpecialSummon(selected,0,tp,tp,false,false,POS_FACEUP)
end
function s.nameop(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 local idx=Duel.SelectOption(tp,aux.Stringid(id,5),aux.Stringid(id,4),aux.Stringid(id,3))+1
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CHANGE_CODE)
 e1:SetValue(({CARD_SLIFER,CARD_OBELISK,CARD_RA})[idx])
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(e1)
end
