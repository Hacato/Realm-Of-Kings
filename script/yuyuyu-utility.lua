-- Compatibility helpers for Ray's YuYuYu anime card batch.
-- Restored by Maren Vale; uses the database setcode 0x902.
YuYuYu=YuYuYu or {}
local SET=0x902
function YuYuYu.DestroyPendulumEffect(c,desc,o)
    local e=Effect.CreateEffect(c)
    e:SetDescription(desc)
    e:SetCategory(o.category|CATEGORY_DESTROY)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetRange(LOCATION_PZONE)
    e:SetCountLimit(1,{o.hopt,0})
    e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
        if chk==0 then return e:GetHandler():IsDestructable() and o.target(e,tp,eg,ep,ev,re,r,rp,0) end
        Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
        if o.setoperationinfo then o.setoperationinfo(e,tp,eg,ep,ev,re,r,rp) end
    end)
    e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
        local c=e:GetHandler()
        if c:IsRelateToEffect(e) and Duel.Destroy(c,REASON_EFFECT)>0 then o.effect(e,tp,eg,ep,ev,re,r,rp) end
    end)
    return e
end
function YuYuYu.DestroyEffect(c,desc,o)
    local e=Effect.CreateEffect(c)
    e:SetDescription(desc)
    if o.category then e:SetCategory(o.category) end
    e:SetType(EFFECT_TYPE_SINGLE|(o.force and EFFECT_TYPE_TRIGGER_F or EFFECT_TYPE_TRIGGER_O))
    e:SetCode(EVENT_DESTROYED)
    e:SetProperty(EFFECT_FLAG_DELAY|(o.cardtarget and EFFECT_FLAG_CARD_TARGET or 0))
    e:SetCountLimit(1,{o.hopt,2})
    e:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
        local tc=e:GetHandler()
        return tc:IsReason(REASON_BATTLE) or (tc:IsReason(REASON_EFFECT) and tc:GetPreviousControler()==tc:GetOwner() and rp==1-tc:GetOwner())
    end)
    if o.target then e:SetTarget(o.target) end
    e:SetOperation(o.operation)
    return e
end
function YuYuYu.RitualFilter(c)
    return c:IsSetCard(SET) and c:IsRitualMonster() and (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup())
end
function YuYuYu.RitualMatFilter(c,e,tp)
    return c:IsControler(tp) and c:IsLocation(LOCATION_HAND|LOCATION_MZONE)
end
function YuYuYu.RitualCheck(e,tp,lv,loc)
    local tg=Ritual.Target({filter=YuYuYu.RitualFilter,lvtype=RITPROC_EQUAL,lv=lv,location=loc,matfilter=YuYuYu.RitualMatFilter,requirementfunc=Card.GetLevel})
    return tg(e,tp,Group.CreateGroup(),tp,0,nil,0,tp,0)
end
function YuYuYu.RitualOperation(e,tp,lv,loc)
    local success=false
    local op=Ritual.Operation({filter=YuYuYu.RitualFilter,lvtype=RITPROC_EQUAL,lv=lv,location=loc,matfilter=YuYuYu.RitualMatFilter,requirementfunc=Card.GetLevel,stage2=function(mat,e,tp,eg,ep,ev,re,r,rp,tc)
        success=tc:IsLocation(LOCATION_MZONE) and tc:IsRitualSummoned()
    end})
    op(e,tp,Group.CreateGroup(),tp,0,nil,0,tp)
    return success
end
