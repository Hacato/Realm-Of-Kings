--The Wicked Eclipse
--Original design by YudicBear12; EDOPro implementation for Realm of Kings
local s,id=GetID()
local DREAD=62180201
local DIVINE=7373632
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,{100000341,100000350},s.matfilter)
 c:AddMustBeFusionSummoned()
 --Treated as The Wicked Dreadroot on the face-up field
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetCode(EFFECT_CHANGE_CODE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetValue(DREAD)
 c:RegisterEffect(e1)
 --Name changes otherwise replace the engine's inherent setcodes.
 local e1a=Effect.CreateEffect(c)
 e1a:SetType(EFFECT_TYPE_SINGLE)
 e1a:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_SINGLE_RANGE)
 e1a:SetCode(EFFECT_ADD_SETCODE)
 e1a:SetRange(LOCATION_MZONE)
 e1a:SetValue((0xb01<<16)|0x4b2)
 c:RegisterEffect(e1a)
 --Also a Dragon
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_ADD_RACE)
 e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e2:SetValue(RACE_DRAGON)
 c:RegisterEffect(e2)
 --Record Dreadroot material
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EVENT_SPSUMMON_SUCCESS)
 e3:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION) and e:GetHandler():GetMaterial():IsExists(Card.IsCode,1,nil,DREAD) end)
 e3:SetOperation(function(e) e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1) end)
 c:RegisterEffect(e3)
 --Halve ATK of opponent's qualifying monsters
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_FIELD)
 e4:SetCode(EFFECT_SET_ATTACK_FINAL)
 e4:SetRange(LOCATION_MZONE)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetTargetRange(0,LOCATION_MZONE)
 e4:SetCondition(function(e) local sc=e:GetHandler() return sc:IsSummonType(SUMMON_TYPE_FUSION) and sc:GetFlagEffect(id)>0 end)
 e4:SetTarget(function(e,tc) return tc:IsFaceup() and (tc:IsLevelAbove(5) or tc:IsRankAbove(5) or tc:IsLinkAbove(2)) end)
 e4:SetValue(function(e,tc) return math.ceil(tc:GetAttack()/2) end)
 c:RegisterEffect(e4)
 --Piercing
 local e5=Effect.CreateEffect(c)
 e5:SetType(EFFECT_TYPE_SINGLE)
 e5:SetCode(EFFECT_PIERCE)
 c:RegisterEffect(e5)
 --Divine Evolution protection, applied to either player's effects and Tributes
 local e6=Effect.CreateEffect(c)
 e6:SetType(EFFECT_TYPE_SINGLE)
 e6:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e6:SetRange(LOCATION_MZONE)
 e6:SetCondition(function(e) return e:GetHandler():GetFlagEffect(DIVINE)>0 end)
 e6:SetCode(EFFECT_UNRELEASABLE_SUM)
 e6:SetValue(1)
 c:RegisterEffect(e6)
 local e7=e6:Clone()
 e7:SetCode(EFFECT_UNRELEASABLE_NONSUM)
 c:RegisterEffect(e7)
 local e8=e6:Clone()
 e8:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 c:RegisterEffect(e8)
 local e9=e6:Clone()
 e9:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 c:RegisterEffect(e9)
 --Revive Dreadroot once per duel when destroyed or banished by effect
 local e10=Effect.CreateEffect(c)
 e10:SetDescription(aux.Stringid(id,0))
 e10:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e10:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e10:SetCode(EVENT_DESTROYED)
 e10:SetProperty(EFFECT_FLAG_DELAY)
 e10:SetCountLimit(1,id,EFFECT_COUNT_CODE_DUEL)
 e10:SetCondition(s.descon)
 e10:SetTarget(s.sptg)
 e10:SetOperation(s.spop)
 c:RegisterEffect(e10)
 local e11=e10:Clone()
 e11:SetCode(EVENT_REMOVE)
 e11:SetCondition(s.bancon)
 c:RegisterEffect(e11)
end
s.listed_names={100000341,100000350,DREAD,DIVINE}
s.listed_series={0x4b2,0xb01}
function s.matfilter(c,fc,sumtype,tp)
 return c:IsLevel(10) and c:IsRace(RACE_FIEND,fc,sumtype,tp)
end
function s.descon(e)
 local c=e:GetHandler()
 return c:IsSummonType(SUMMON_TYPE_FUSION) and c:IsPreviousLocation(LOCATION_MZONE)
end
function s.bancon(e)
 local c=e:GetHandler()
 return s.descon(e) and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_DESTROY)
end
function s.spfilter(c,e,tp)
 return c:IsCode(DREAD) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP) end
end
