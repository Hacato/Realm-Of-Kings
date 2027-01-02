--Traitor of The Ashened City
local s,id=GetID()
s.listed_series={0x1a5}
s.listed_names={3055018,8540986,78783557,800000021}
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMixRep(c,true,true,s.pymat,1,99,s.ashmat)
 -- Alternative inherent Special Summon (not a Fusion Summon).
 local e0=Effect.CreateEffect(c)
 e0:SetDescription(aux.Stringid(id,0))
 e0:SetType(EFFECT_TYPE_FIELD)
 e0:SetCode(EFFECT_SPSUMMON_PROC)
 e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e0:SetRange(LOCATION_EXTRA)
 e0:SetCondition(s.sprcon)
 e0:SetTarget(s.sprtg)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,1))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE)
 e1:SetType(EFFECT_TYPE_QUICK_O)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e1:SetRange(LOCATION_MZONE)
 e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
 e1:SetCountLimit(1,0,EFFECT_COUNT_CODE_CHAIN)
 e1:SetCondition(s.spcon)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 -- Opponent cannot respond directly to your qualifying activations, on either turn.
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetCode(EFFECT_CANNOT_ACTIVATE)
 e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e2:SetRange(LOCATION_MZONE)
 e2:SetTargetRange(0,1)
 e2:SetValue(s.chlimit)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e3:SetCondition(s.indcon)
 e3:SetValue(1)
 c:RegisterEffect(e3)
end
function s.ashmat(c,fc,st,tp)
 return c:IsMonster() and c:IsSetCard(0x1a5,fc,st,tp)
end
function s.pymat(c,fc,st,tp)
 return c:IsMonster() and c:IsRace(RACE_PYRO,fc,st,tp)
end
-- Generic destruction immunity can apply even to costs. Effect-only
-- protection does not prevent destruction for this summon procedure.
function s.costdestructible(c,tp)
 if not c:IsDestructable() then return false end
 for _,ef in ipairs({c:IsHasEffect(EFFECT_INDESTRUCTABLE)}) do
  local v=ef:GetValue()
  if type(v)=="function" then
   if v(ef,nil,REASON_COST,tp) then return false end
  elseif v and v~=0 then return false end
 end
 return true
end
function s.desfilter(c,e,tp,fc)
 return c:IsFaceup() and c:IsSetCard(0x1a5) and s.costdestructible(c,tp)
  and Duel.GetLocationCountFromEx(tp,tp,Group.FromCards(c),fc)>0
end
function s.fzonefilter(c,tp)
 return c:IsFaceup() and c:IsCode(3055018) and s.costdestructible(c,tp)
end
function s.sprcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 return Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_MZONE,0,1,nil,e,tp,c)
  and Duel.IsExistingMatchingCard(s.fzonefilter,tp,LOCATION_FZONE,LOCATION_FZONE,1,nil,tp)
end
function s.sprtg(e,tp,eg,ep,ev,re,r,rp,c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,s.desfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp,c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local f=Duel.SelectMatchingCard(tp,s.fzonefilter,tp,LOCATION_FZONE,LOCATION_FZONE,1,1,nil,tp)
 if #g~=1 or #f~=1 then return false end
 g:Merge(f)
 -- Procedure target returns false to abort if destruction was prevented/replaced.
 Duel.Destroy(g,REASON_COST)
 local dg=Duel.GetOperatedGroup()
 return dg and dg:Includes(g) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function s.spcon(e,tp)
 return Duel.GetTurnPlayer()~=tp and (Duel.IsMainPhase() or Duel.IsBattlePhase())
end
function s.spfilter(c,e,tp)
 return c:IsRace(RACE_PYRO) and c:IsAttribute(ATTRIBUTE_DARK)
  and not c:IsCode(id) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.spfilter(chkc,e,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,math.max(g:GetFirst():GetAttack(),0))
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
  local code=tc:GetCode()
  Duel.Damage(tp,math.max(tc:GetAttack(),0),REASON_EFFECT)
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_FIELD)
  e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
  e1:SetCode(EFFECT_CANNOT_SUMMON)
  e1:SetTargetRange(1,0)
  e1:SetTarget(function(_,sc) return sc:IsCode(code) end)
  e1:SetReset(RESET_PHASE+PHASE_END)
  Duel.RegisterEffect(e1,tp)
  local e2=e1:Clone()
  e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
  Duel.RegisterEffect(e2,tp)
  local e3=e1:Clone()
  e3:SetCode(EFFECT_CANNOT_FLIP_SUMMON)
  Duel.RegisterEffect(e3,tp)
 end
end
function s.chlimit(e,re,rp)
 local ct=Duel.GetCurrentChain()
 if ct==0 then return false end
 local pe,pp=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER)
 if not pe or pp~=e:GetHandlerPlayer() then return false end
 local pc=pe:GetHandler()
 return (pe:IsActiveType(TYPE_MONSTER) and pc:IsRace(RACE_PYRO) and pc:IsAttribute(ATTRIBUTE_DARK))
  or (pe:IsActiveType(TYPE_SPELL) and pc:IsCode(3055018))
end
function s.veidos(c)
 return c:IsFaceup() and c:IsMonster() and (c:IsCode(8540986,78783557,800000021) or c:IsSetCard(0xf29))
end
function s.indcon(e)
 return Duel.IsExistingMatchingCard(s.veidos,e:GetHandlerPlayer(),LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
